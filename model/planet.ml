open Yocaml
open Util

type t = { title : string; description : string option; rating : float option }

let validate =
  let open Data.Validation in
  record (fun fields ->
      let+ title = required fields "title" string
      and+ description = optional fields "description" string
      and+ rating = optional fields "rating" float in
      { title; description; rating })

let normalize { title; description; rating } =
  let open Data in
  [
    ("title", string title);
    ("description", option string description);
    ("rating", option float rating);
    ("has_description", exists_from_opt description);
    ("has_rating", exists_from_opt rating);
  ]

let entity_name = "planet"
let neutral = Ok { title = ""; description = None; rating = None }
