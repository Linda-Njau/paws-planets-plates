open Yocaml

let exists_from_opt x = x |> Option.is_some |> Data.bool
