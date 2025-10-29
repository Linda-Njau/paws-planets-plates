open Yocaml

let www = Path.rel [ "_www" ]
let assets = Path.rel [ "assets" ]
let images = Path.(assets / "images")
let css = Path.(assets / "css")
let content = Path.rel [ "content" ]
let paws = Path.(content / "paws")
let planets = Path.(content / "planets")
let plates = Path.(content / "plates")
let templates = Path.(assets / "templates")

let with_ext exts file =
  List.exists (fun ext -> Path.has_extension ext file) exts

let is_markdown = with_ext [ "md"; "markdown"; "mdown" ]

let track_binary =
  Sys.executable_name |> Yocaml.Path.from_string |> Pipeline.track_file

let copy_images =
  let images_path = Path.(www / "images")
  and where = with_ext [ "svg"; "png"; "jpg"; "gif" ] in
  Batch.iter_files ~where images (Action.copy_file ~into:images_path)

let create_css =
  let css_path = Path.(www / "style.css") in
  let pipeline =
    let open Task in
    let+ () = track_binary
    and+ content =
      Pipeline.pipe_files ~separator:"\n"
        Path.[ css / "reset.css"; css / "style.css"; css / "index.css"; css / "paws.css"; css / "planets.css"]
    in
    content
  in
  Action.Static.write_file css_path pipeline

type document_kind = Planet | Plate | Paw

let document_path document_kind path =
  let into =
    match document_kind with
    | Planet -> Path.(www / "planets")
    | Plate -> Path.(www / "plates")
    | Paw -> Path.(www / "paws")
  in
  path |> Path.move ~into |> Path.change_extension "html"

let get_specific_template document_kind =
  let file =
    match document_kind with
    | Planet -> "planet.html"
    | Plate -> "plate.html"
    | Paw -> "paw.html"
  in
  Path.(templates / file)

let document_sources = function
  | Planet -> planets
  | Plate -> plates
  | Paw -> paws

module type ARCHETYPE = sig
  include Yocaml.Required.DATA_INJECTABLE
  include Yocaml.Required.DATA_READABLE with type t := t
end

let document_archetype : document_kind -> (module ARCHETYPE) = function
  | Planet -> (module Model.Planet)
  | Plate -> (module Model.Plate)
  | Paw -> (module Model.Paw)

let create_document document_kind source =
  let module Archetype = (val document_archetype document_kind) in
  let target = document_path document_kind source
  and pipeline =
    let open Task in
    let+ () = track_binary
    and+ templates =
      Yocaml_jingoo.read_templates
        Path.[ get_specific_template document_kind; templates / "layout.html" ]
    and+ metadata, content =
      Yocaml_yaml.Pipeline.read_file_with_metadata (module Archetype) source
    in
    content |> Yocaml_markdown.from_string_to_html
    |> templates (module Archetype) ~metadata
  in
  Action.Static.write_file target pipeline

let create_document document_kind =
  let where = is_markdown in
  let sources = document_sources document_kind in
  Batch.iter_files ~where sources (create_document document_kind)

let create_planets = create_document Planet
let create_plates = create_document Plate
let create_paws = create_document Paw

let create_planets_index =
  let compute_link source =
    let into = Path.abs [ "planets" ] in
    source |> Path.move ~into |> Path.change_extension "html"
  in
  (* Fetch all markdown files under content/planets *)
  let fetch_planets (module P : Required.DATA_PROVIDER) ?(filter = fun x -> x)
      ?(on = `Source) ~where ~compute_link path =
    let open Task in
    Pipeline.fetch ~only:`Files ~where ~on:(`Source)
      (fun file ->
        let open Eff in
        let url = compute_link file in
        let+ metadata, _content =
          Eff.read_file_with_metadata (module P) (module Model.Planet) ~on file
        in
        (url, metadata))
      path
    >>| fun planets -> filter planets
  in
  let source = Path.(content / "planets.md") in
  let index_path =
    source |> Path.move ~into:www |> Path.change_extension "html"
  in
  let pipeline =
    let open Task in
    let+ () = track_binary
    and+ templates =
      Yocaml_jingoo.read_templates
        Path.[ templates / "planets.html"; templates / "layout.html" ]
    and+ planets =
      fetch_planets
        (module Yocaml_yaml)
        ~where:is_markdown ~compute_link
        Path.(content / "planets")
    and+ metadata, content =
      Yocaml_yaml.Pipeline.read_file_with_metadata
        (module Archetype.Page)
        source
    in
    (* Inject list of planets into metadata *)
    let metadata = Model.Planets.with_page ~page:metadata ~planets in
    content |> Yocaml_markdown.from_string_to_html
    |> templates (module Model.Planets) ~metadata
  in
  Action.Static.write_file index_path pipeline


let create_paws_index =
  let compute_link source =
    let into = Path.abs [ "paws" ] in
    source |> Path.move ~into |> Path.change_extension "html"
  in
  (* Fetch all markdown files under content/paws *)
  let fetch_paws (module P : Required.DATA_PROVIDER) ?(filter = fun x -> x)
      ?(on = `Source) ~where ~compute_link path =
    let open Task in
    Pipeline.fetch ~only:`Files ~where ~on:(`Source)
      (fun file ->
        let open Eff in
        let url = compute_link file in
        let+ metadata, _content =
          Eff.read_file_with_metadata (module P) (module Model.Paw) ~on file
        in
        (url, metadata))
      path
    >>| fun paws -> filter paws
  in
  let source = Path.(content / "paws.md") in
  let index_path =
    source |> Path.move ~into:www |> Path.change_extension "html"
  in
  let pipeline =
    let open Task in
    let+ () = track_binary
    and+ templates =
      Yocaml_jingoo.read_templates
        Path.[ templates / "paws.html"; templates / "layout.html" ]
    and+ paws =
      fetch_paws
        (module Yocaml_yaml)
        ~where:is_markdown ~compute_link
        Path.(content / "paws")
    and+ metadata, content =
      Yocaml_yaml.Pipeline.read_file_with_metadata
        (module Archetype.Page)
        source
    in
    (* Inject list of paws into metadata *)
    let metadata = Model.Paws.with_page ~page:metadata ~paws in
    content |> Yocaml_markdown.from_string_to_html
    |> templates (module Model.Paws) ~metadata
  in
  Action.Static.write_file index_path pipeline

let create_index =
  let source = Path.(content / "index.md") in
  let index_path =
    source |> Path.move ~into:www |> Path.change_extension "html"
  in
  let pipeline =
    let open Task in
    let+ () = track_binary
    and+ templates =
      Yocaml_jingoo.read_templates
        Path.
          [
            templates / "index.html";
            templates / "layout.html";
          ]
    and+ metadata, content =
      Yocaml_yaml.Pipeline.read_file_with_metadata
        (module Archetype.Page)
        source
    in
    content |> Yocaml_markdown.from_string_to_html
    |> templates (module Archetype.Page) ~metadata
  in
  Action.Static.write_file index_path pipeline

let program () =
  let open Eff in
  let cache = Path.(www / ".cache") in
  Action.restore_cache cache >>= copy_images >>= create_css
  >>= create_planets >>= create_plates >>= create_paws >>= create_index
  >>= create_paws_index   >>= create_planets_index  >>= Action.store_cache cache

let () =
  match Sys.argv.(1) with
  | "server" -> Yocaml_unix.serve ~level:`Info ~target:www ~port:8000 program
  | _ | (exception _) -> Yocaml_unix.run ~level:`Debug program