;; ネオンショット：画面の粒（パーティクル）の動きを計算する WebAssembly
;; 1つの粒 = 12個のf32：x, y, vx, vy, g, drag, age, life, rot, vr, tx, ty（txがNaNなら引き寄せなし）
(module
  (memory (export "mem") 1)
  (func (export "step") (param $n i32) (param $dt f32)
    (local $i i32) (local $p i32) (local $k f32) (local $tx f32) (local $vx f32) (local $vy f32)
    (local.set $i (i32.const 0))
    (block $done
      (loop $lp
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $p (i32.mul (local.get $i) (i32.const 48)))
        ;; age += dt
        (f32.store offset=24 (local.get $p) (f32.add (f32.load offset=24 (local.get $p)) (local.get $dt)))
        ;; 空気の抵抗：v *= 1 - drag*dt
        (local.set $k (f32.sub (f32.const 1) (f32.mul (f32.load offset=20 (local.get $p)) (local.get $dt))))
        (local.set $vx (f32.mul (f32.load offset=8 (local.get $p)) (local.get $k)))
        (local.set $vy (f32.add (f32.mul (f32.load offset=12 (local.get $p)) (local.get $k)) (f32.mul (f32.load offset=16 (local.get $p)) (local.get $dt))))
        (f32.store offset=8 (local.get $p) (local.get $vx))
        (f32.store offset=12 (local.get $p) (local.get $vy))
        ;; 位置と回転
        (f32.store offset=0 (local.get $p) (f32.add (f32.load offset=0 (local.get $p)) (f32.mul (local.get $vx) (local.get $dt))))
        (f32.store offset=4 (local.get $p) (f32.add (f32.load offset=4 (local.get $p)) (f32.mul (local.get $vy) (local.get $dt))))
        (f32.store offset=32 (local.get $p) (f32.add (f32.load offset=32 (local.get $p)) (f32.mul (f32.load offset=36 (local.get $p)) (local.get $dt))))
        ;; 引き寄せ（txがNaNでなければ）
        (local.set $tx (f32.load offset=40 (local.get $p)))
        (if (f32.eq (local.get $tx) (local.get $tx))
          (then
            (local.set $k (f32.mul (local.get $dt) (f32.const 6)))
            (f32.store offset=0 (local.get $p) (f32.add (f32.load offset=0 (local.get $p)) (f32.mul (f32.sub (local.get $tx) (f32.load offset=0 (local.get $p))) (local.get $k))))
            (f32.store offset=4 (local.get $p) (f32.add (f32.load offset=4 (local.get $p)) (f32.mul (f32.sub (f32.load offset=44 (local.get $p)) (f32.load offset=4 (local.get $p))) (local.get $k))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lp)))
  )
)
