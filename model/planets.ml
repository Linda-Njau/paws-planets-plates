open Yocaml

module Item = Planet

type t = { page : Archetype.Page.t; planets : (Path.t * Planet.t) list }

let with_page ~page ~items = { page; planets = items }

let normalize { page; planets } =
  let open Data in
  [
    ("page", Archetype.Page.normalize page |> record);
    ( "items",
      list
        (List.map
           (fun (path, planet) ->
             let fields = Planet.normalize planet in
             record (("url", string (Path.to_string path)) :: fields))
           planets) );
  ]
