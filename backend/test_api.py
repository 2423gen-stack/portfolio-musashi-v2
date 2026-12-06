#!/usr/bin/env python3
"""musashi_api Fortran CGIバイナリの単体・境界値テストスイート。"""

import json
import os
import subprocess
import sys


def invoke_cgi(bin_path: str, method: str, path_info: str, query: str = ""):
    """CGI環境変数を注入して Fortran バイナリを実行し、(status_line, headers, json_body) を返す。"""
    env = os.environ.copy()
    env["REQUEST_METHOD"] = method
    env["PATH_INFO"] = path_info
    env["QUERY_STRING"] = query

    proc = subprocess.run(
        [bin_path],
        env=env,
        capture_output=True,
        text=True,
        timeout=5,
    )
    assert proc.returncode == 0, f"Fortran CGI crashed (rc={proc.returncode}): {proc.stderr}"

    raw = proc.stdout.replace("\r\n", "\n")
    assert "\n\n" in raw, f"Missing CGI header separator in output:\n{raw}"
    head, body = raw.split("\n\n", 1)

    headers = {}
    for line in head.splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            headers[k.strip().lower()] = v.strip()

    assert headers.get("content-type", "").startswith("application/json"), headers
    data = json.loads(body)
    return headers.get("status", "200 OK"), data


def main():
    bin_path = sys.argv[1] if len(sys.argv) > 1 else "./musashi_api"

    # 1. GET /api/health
    status, data = invoke_cgi(bin_path, "GET", "/api/health")
    assert status.startswith("200"), status
    assert data["status"] == "ok", data
    assert data["engine"] == "Fortran-gfortran", data
    assert data["architecture"] == "Gorin-S3-POCS", data

    # 2. GET /api/quantum-bench (デフォルト反復 & 指定反復)
    status, bench = invoke_cgi(bin_path, "GET", "/api/quantum-bench", "iterations=32")
    assert status.startswith("200"), status
    assert bench["rings"] == 5, bench
    assert bench["iterations"] == 32, bench
    assert 0.0 <= bench["residual_stress"] < 1e-3, bench
    assert bench["elapsed_us"] >= 0, bench
    assert len(bench["ring_energies"]) == 5, bench

    # 3. 不正反復指定時の安全クランプ（クラッシュしないこと）
    status, clamped = invoke_cgi(bin_path, "GET", "/api/quantum-bench", "iterations=9999999")
    assert status.startswith("200"), status
    assert clamped["iterations"] <= 1024, clamped

    # 4. 未知エンドポイント -> 404 JSON
    status, not_found = invoke_cgi(bin_path, "GET", "/api/unknown")
    assert status.startswith("404"), status
    assert not_found["error"] == "not_found", not_found

    # 5. 非対応メソッド -> 405 JSON
    status, method_err = invoke_cgi(bin_path, "POST", "/api/health")
    assert status.startswith("405"), status
    assert method_err["error"] == "method_not_allowed", method_err

    print("ALL FORTRAN CGI TESTS PASSED (5/5)")


if __name__ == "__main__":
    main()
