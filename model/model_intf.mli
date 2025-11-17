module Planet : sig
  include Yocaml.Required.DATA_READABLE with type t = Planet.t
   val normalize : t -> (string * Yocaml.Data.t) list
end

module Paw : sig
  include Yocaml.Required.DATA_READABLE with type t = Paw.t
   val normalize : t -> (string * Yocaml.Data.t) list
end

module Plate : sig
  include Yocaml.Required.DATA_READABLE with type t = Plate.t
   val normalize : t -> (string * Yocaml.Data.t) list
end

module type S = sig
  type t
  module Item : sig
    include Yocaml.Required.DATA_READABLE
    val normalize : t -> (string * Yocaml.Data.t) list
  end
  val with_page : page:Yocaml.Archetype.Page.t -> items:(Yocaml.Path.t * Item.t) list -> t
  val normalize : t -> (string * Yocaml.Data.t) list
end

module Planets : S
module Paws : S