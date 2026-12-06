!> @file musashi_api.f90
!! @brief 宮本武蔵『五輪書』ポートフォリオ用・疎結合 Fortran バックエンド (CGI/FastCGI)
!! @details 4次元単位球面 S^3 上の五輪5要素 (地・水・火・風・空) に対して
!!          POCS (凸射影反復) 幾何学緩和を実行し、JSON形式でテレメトリを返す。
program musashi_api
  use iso_fortran_env, only: int64, real64
  implicit none

  character(len=256) :: method, path_info, query_str
  integer :: stat_m, stat_p, stat_q
  integer :: iters

  call get_environment_variable("REQUEST_METHOD", method, status=stat_m)
  if (stat_m /= 0) method = "GET"

  call get_environment_variable("PATH_INFO", path_info, status=stat_p)
  if (stat_p /= 0) then
    call get_environment_variable("SCRIPT_NAME", path_info, status=stat_p)
    if (stat_p /= 0) path_info = "/api/health"
  end if

  call get_environment_variable("QUERY_STRING", query_str, status=stat_q)
  if (stat_q /= 0) query_str = ""

  if (trim(method) /= "GET" .and. trim(method) /= "HEAD") then
    call emit_json_response("405 Method Not Allowed", &
      '{"error":"method_not_allowed","engine":"Fortran-gfortran"}')
    stop 0
  end if

  select case (trim(path_info))
  case ("/api/health", "/health", "/")
    call handle_health()
  case ("/api/quantum-bench", "/quantum-bench")
    iters = parse_iterations(query_str)
    call handle_quantum_bench(iters)
  case default
    call emit_json_response("404 Not Found", &
      '{"error":"not_found","engine":"Fortran-gfortran"}')
  end select

contains

  !> HTTP CGI レスポンスヘッダと JSON 本文を標準出力へ送出する。
  subroutine emit_json_response(status_text, json_body)
    character(len=*), intent(in) :: status_text, json_body
    write(*, '(A)') "Status: " // trim(status_text)
    write(*, '(A)') "Content-Type: application/json; charset=utf-8"
    write(*, '(A)') "Cache-Control: no-store"
    write(*, '(A)') ""
    write(*, '(A)') trim(json_body)
  end subroutine emit_json_response

  !> QUERY_STRING から `iterations=<N>` を抽出し [1, 1024] に安全クランプする。
  integer function parse_iterations(q)
    character(len=*), intent(in) :: q
    integer :: pos, ios, val
    integer :: i, end_pos

    parse_iterations = 24
    pos = index(q, "iterations=")
    if (pos == 0) return

    pos = pos + len("iterations=")
    end_pos = pos - 1
    do i = pos, len_trim(q)
      if (q(i:i) < '0' .or. q(i:i) > '9') exit
      end_pos = i
    end do

    if (end_pos < pos) return
    read(q(pos:end_pos), *, iostat=ios) val
    if (ios == 0) then
      if (val < 1) val = 1
      if (val > 1024) val = 1024
      parse_iterations = val
    end if
  end function parse_iterations

  !> ヘルスチェック JSON を出力する。
  subroutine handle_health()
    character(len=512) :: body
    body = '{"status":"ok","engine":"Fortran-gfortran",' // &
           '"architecture":"Gorin-S3-POCS","node":"node03","rings":5}'
    call emit_json_response("200 OK", body)
  end subroutine handle_health

  !> 5要素 (地・水・火・風・空) の 4次元単位球面 S^3 POCS 幾何学収束ベンチマークを実行する。
  subroutine handle_quantum_bench(num_iters)
    integer, intent(in) :: num_iters
    integer, parameter :: N = 5
    real(real64) :: pos(4, N), prev(4, N), force(4)
    real(real64) :: ring_energy(N)
    real(real64) :: dot_val, diff, stress, init_stress
    real(real64) :: theta, phi
    integer(int64) :: t0, t1, rate, elapsed_us
    integer :: i, j, d, it
    character(len=1024) :: body

    call system_clock(t0, rate)

    ! 1. 黄金角に基づく 4次元単位球面 S^3 上への初期配置
    do i = 1, N
      theta = real(i, real64) * 2.399963229728653_real64
      phi = (real(i, real64) - 0.5_real64) / real(N, real64)
      pos(1, i) = cos(theta) * sqrt(max(0.0_real64, 1.0_real64 - phi * phi))
      pos(2, i) = sin(theta) * sqrt(max(0.0_real64, 1.0_real64 - phi * phi))
      pos(3, i) = phi
      pos(4, i) = 0.15_real64 * sin(real(i * 3, real64))
      call normalize4(pos(:, i))
    end do

    init_stress = compute_stress(pos, N)

    ! 2. POCS 凸射影反復 (五輪要素の調和収束)
    do it = 1, num_iters
      prev = pos
      do i = 1, N
        force = 0.0_real64
        do j = 1, N
          if (i == j) cycle
          do d = 1, 4
            force(d) = force(d) + 0.12_real64 * (prev(d, j) - prev(d, i))
          end do
        end do
        do d = 1, 4
          pos(d, i) = prev(d, i) + force(d)
        end do
        call normalize4(pos(:, i))
      end do
    end do

    stress = compute_stress(pos, N)

    do i = 1, N
      ring_energy(i) = 0.0_real64
      do j = 1, N
        if (i == j) cycle
        dot_val = dot_product(pos(:, i), pos(:, j))
        diff = 1.0_real64 - dot_val
        ring_energy(i) = ring_energy(i) + diff * diff
      end do
      ring_energy(i) = ring_energy(i) / real(N - 1, real64)
    end do

    call system_clock(t1)
    if (rate > 0_int64) then
      elapsed_us = ((t1 - t0) * 1000000_int64) / rate
    else
      elapsed_us = 0_int64
    end if

    write(body, '(A,I0,A,F10.6,A,F10.6,A,I0,A,F8.5,A,F8.5,A,F8.5,A,F8.5,A,F8.5,A)') &
      '{"status":"ok","engine":"Fortran-gfortran","rings":5,"iterations":', num_iters, &
      ',"initial_stress":', init_stress, &
      ',"residual_stress":', stress, &
      ',"elapsed_us":', elapsed_us, &
      ',"ring_energies":[', ring_energy(1), ',', ring_energy(2), ',', ring_energy(3), ',', &
      ring_energy(4), ',', ring_energy(5), ']}'

    call emit_json_response("200 OK", body)
  end subroutine handle_quantum_bench

  subroutine normalize4(v)
    real(real64), intent(inout) :: v(4)
    real(real64) :: nrm
    nrm = sqrt(sum(v * v))
    if (nrm > 1.0e-12_real64) then
      v = v / nrm
    else
      v = [1.0_real64, 0.0_real64, 0.0_real64, 0.0_real64]
    end if
  end subroutine normalize4

  real(real64) function compute_stress(pos, n)
    integer, intent(in) :: n
    real(real64), intent(in) :: pos(4, n)
    integer :: i, j, pairs
    real(real64) :: dval, acc
    acc = 0.0_real64
    pairs = 0
    do i = 1, n
      do j = i + 1, n
        dval = 1.0_real64 - dot_product(pos(:, i), pos(:, j))
        acc = acc + abs(dval)
        pairs = pairs + 1
      end do
    end do
    if (pairs > 0) then
      compute_stress = acc / real(pairs, real64)
    else
      compute_stress = 0.0_real64
    end if
  end function compute_stress

end program musashi_api
