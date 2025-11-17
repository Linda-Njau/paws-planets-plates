open Yocaml

module Item = Paw

type t = { page : Archetype.Page.t; paws : (Path.t * Paw.t) list }

let with_page ~page ~items = { page; paws = items }

let normalize { page; paws } =
  let open Data in
  [
    ("page", Archetype.Page.normalize page |> record);
    ( "items",
      list
        (List.map
           (fun (path, paw) ->
             let fields = Paw.normalize paw in
             record (("url", string (Path.to_string path)) :: fields))
           paws) );
  ]
