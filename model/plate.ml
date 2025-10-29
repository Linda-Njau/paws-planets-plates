open Yocaml

type t = { name : string; ingredients : string list; instructions : string }

let validate =
  let open Data.Validation in
  record (fun fields ->
      let+ name = required fields "name" string
      and+ ingredients = required fields "ingredients" (list_of string)
      and+ instructions = required fields "instructions" string in
      { name; ingredients; instructions })

let normalize { name; ingredients; instructions } =
  let open Data in
  [
    ("name", string name);
    ("ingredients", list_of string ingredients);
    ("instructions", string instructions);
  ]

let entity_name = "plate"
let neutral = Ok { name = ""; ingredients = []; instructions = "" }
