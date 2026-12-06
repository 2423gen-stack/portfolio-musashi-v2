# `gen-portfolio_musashiV2` 仕様書（Nginx × Fortran 2008 バックエンド変態構成）

> **コンセプト**: 表は宮本武蔵『枯木鳴鵙図』と『五輪書』を体現した超軽量 Astro ペライチ、裏は数値計算の原点 **Fortran (`gfortran`) ネイティブバイナリ** が FastCGI 経由で 4次元単位球面 $S^3$ の幾何学収束計算を **数マイクロ秒 (`~7 us`)** で叩き出す、究極の引き算＆疎結合 1コンテナ仕様。

---

## 1. 全体アーキテクチャ

```text
[Internet / Cloudflare Edge]
        │  HTTPS (https://gen-nishizumi.jp)
        ▼
[Node 03: hns-tunnel (cloudflared)]  ──► http://192.168.0.39:4322
  (Tunnel ID: 4ea311dd-12db-4308-8552-3304cc92a007)
        │
        ▼
┌─────────────────────────────────────────────────────────────┐
│ Docker Container: musashi-portfolio-v2 (nginx:alpine)       │
│ Port: 4322 -> 80                                            │
│                                                             │
│  ├─ GET /              ──► Astro 静的配信 (/usr/share/nginx/html)
│  └─ GET /api/*         ──► FastCGI (unix:/var/run/fcgiwrap.socket)
│                              └─► /usr/local/bin/musashi_api (Fortran 2008)
└─────────────────────────────────────────────────────────────┘
```

### なぜこの構成なのか（設計思想）
- **「外側の器は枯れた標準品、中身のコアで思いっきり尖る」**:
  HTTP ヘッダ解析・Gzip 圧縮・Keep-Alive・異常パケット防御は `nginx:alpine` に完全委譲し、Fortran 側は純粋な計算と CGI JSON 出力だけに専念させることで、**絶対に落ちず・超軽量で・技術的インパクト全振り** の構成を実現している。
- **ホスト OS 非汚染 ＆ 3秒撤去**:
  Node 03 のホスト側には `gfortran` も `nginx` も一切導入せず、すべてマルチステージ `Dockerfile` 内に閉じ込めている。不要になれば `docker compose down --rmi all` とディレクトリ削除だけで跡形もなく消せる。
- **ブログ環境との非干渉**:
  Node 03 で稼働中のブログ（`hns-app:4321`, `hns-pocketbase:8091`）とはポート（`4322`）および Compose プロジェクトを完全分離している。

---

## 2. コンテナ・ファイル構成

| パス | 役割 |
| :--- | :--- |
| [Dockerfile](file:///home/gen/Projects/gen-portfolio_musashiV2/Dockerfile) | 3段マルチステージビルド（`node:22-alpine` で Astro ビルド ＋ `alpine:3.21` で `gfortran -O3` コンパイル ➔ `nginx:alpine` に統合） |
| [docker-compose.yml](file:///home/gen/Projects/gen-portfolio_musashiV2/docker-compose.yml) | コンテナ名 `musashi-portfolio-v2`、ポート `4322:80`、`restart: unless-stopped` |
| [docker/entrypoint.sh](file:///home/gen/Projects/gen-portfolio_musashiV2/docker/entrypoint.sh) | `spawn-fcgi -u nginx -g nginx -s /var/run/fcgiwrap.socket -M 666 -- /usr/bin/fcgiwrap -c 2` を起動後、`nginx` をフォアグラウンド実行 |
| [docker/nginx.conf](file:///home/gen/Projects/gen-portfolio_musashiV2/docker/nginx.conf) | `/` の静的配信・30日アセットキャッシュ・`/api/` の FastCGI 中継設定 |
| [backend/musashi_api.f90](file:///home/gen/Projects/gen-portfolio_musashiV2/backend/musashi_api.f90) | Fortran 2008 バックエンド本体（CGI 環境変数 `REQUEST_METHOD`, `PATH_INFO`, `QUERY_STRING` を処理） |
| [backend/test_api.py](file:///home/gen/Projects/gen-portfolio_musashiV2/backend/test_api.py) | Fortran CGI バイナリの単体・境界値テスト（5/5 ケース） |
| [src/pages/index.astro](file:///home/gen/Projects/gen-portfolio_musashiV2/src/pages/index.astro) | Astro ペライチ本体（フッターの `#fortran-telemetry` から非同期 `fetch` で Fortran API と疎結合連携） |

---

## 3. Fortran バックエンド API 仕様 (`backend/musashi_api.f90`)

### `GET /api/health`
稼働ステータスとエンジン情報を返す。
```json
{"status":"ok","engine":"Fortran-gfortran","architecture":"Gorin-S3-POCS","node":"node03","rings":5}
```

### `GET /api/quantum-bench?iterations=<N>`
五輪書の 5要素（地・水・火・風・空）を 4次元単位球面 $S^3$ 上へ黄金角配置し、指定回数 `iterations`（`1..1024` に安全クランプ、既定 `24`）の **POCS（凸射影反復）幾何学緩和計算** を倍精度実数（`real64`）で実行して結果を返す。
```json
{"status":"ok","engine":"Fortran-gfortran","rings":5,"iterations":24,"initial_stress":  0.928591,"residual_stress":  0.000000,"elapsed_us":7,"ring_energies":[ 0.00000, 0.00000, 0.00000, 0.00000, 0.00000]}
```

### エラー・境界ハンドリング
- 未定義パス ➔ `404 Not Found` JSON (`{"error":"not_found","engine":"Fortran-gfortran"}`)
- `GET` / `HEAD` 以外のメソッド ➔ `405 Method Not Allowed` JSON (`{"error":"method_not_allowed","engine":"Fortran-gfortran"}`)

---

## 4. フロントエンド疎結合設計の注意点
- フッターの `#fortran-telemetry-btn` クリック、または初期ロード時に `/api/quantum-bench?iterations=24` を非同期 `fetch` する。
- 静的プレビュー等で `/api/` が存在しない環境でもエラーを出さず待機表示（`Fortran S³ Engine · Standby`）のまま外観を維持する。
- **フォント注意**: フッターは `Baskervville SC`（スモールキャップス）を使用しており、`µ` グリフが存在しないため単位表記は **`us`** としている。

---

## 5. 運用・テスト・撤去コマンドメモ

### Fortran バックエンド単体テスト（ホストに `gfortran` 不要）
```bash
docker run --rm -v "$PWD/backend:/work" -w /work alpine:3.21 sh -c \
  "apk add --no-cache gfortran musl-dev python3 >/dev/null && \
   gfortran -O3 -Wall -Wextra -Werror -o /tmp/musashi_api musashi_api.f90 && \
   python3 test_api.py /tmp/musashi_api"
```

### Node 03 での更新・再起動
```bash
cd /home/gen/Projects/gen-portfolio_musashiV2
docker compose up -d --build
```

### 完全撤去したい場合（ホストを一切汚さず 3秒で更地化）
```bash
cd /home/gen/Projects/gen-portfolio_musashiV2
docker compose down --rmi all
```
※ 対外公開を止める場合は Cloudflare Zero Trust の Public Hostname（`gen-nishizumi.jp`）も削除する。

---

## 6. 関連情報
- **GitHub リポジトリ**: `git@github.com:2423gen-stack/portfolio-musashi-v2.git`
- **元プロジェクト（保全）**: `/home/gen/Projects/gen-portfolio_musashi`
- **移行時に撤去した旧リソース**: Node 01 `pg_solver_files` コンテナ（`8089`）、Cloudflare Pages `tec-portfolio` のカスタムドメイン `gen-nishizumi.jp` 紐付け
