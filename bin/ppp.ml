open Yocaml

let www = Path.rel ["_www"]

let program () =
  let open Eff in
  let cache = Path.(www / ".cache") in
  Action.restore_cache cache
  >>= Action.store_cache cache

let () = Yocaml_unix.run ~level: `Debug program