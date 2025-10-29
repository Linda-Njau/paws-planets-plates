open Yocaml
open Util

type t = {
  name : string;
  age : int option;
  breed : string option;
  description : string option;
  url : string option;
}

let validate =
  let open Data.Validation in
  record (fun fields ->
      let+ name = required fields "name" string
      and+ age = optional fields "age" int
      and+ breed = optional fields "breed" string
      and+ description = optional fields "description" string
      and+ url = optional fields "url" string in
      { name; age; breed; description; url })

let normalize { name; age; breed; description; url } =
  let open Data in
  [
    ("name", string name);
    ("age", option int age);
    ("breed", option string breed);
    ("description", option string description);
    ("url", option string url);
    ("has_age", exists_from_opt age);
    ("has_breed", exists_from_opt breed);
    ("has_description", exists_from_opt description);
  ]

let entity_name = "paw"

let neutral =
  Ok { name = ""; breed = None; age = None; description = None; url = None }
