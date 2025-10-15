(lang dune 3.20)
(name paws-planets-plates)
(version dev)
(generate_opam_files)

(license MIT)
(authors "Linda Njau")
(maintainers "Linda Njau")

(package
  (name paws-planets-plates)
  (allow_empty)
  (synopsis "A quirky blog about some of the things that bring me joy; cats, sci-fi, and cooking! Proudly built by YOCaml")
  (description
    "Paws, Planets & Plates: cute cats, my sci-fi reviews, and my tried and tested recipes.")
  (depends
    (ocaml (>= 5.3.0))

    (yocaml (>= 2.5.0))
    (yocaml_unix (>= 2.5.0))

    ;; Dev setup
    (utop :with-dev-setup)
    (ocamlformat :with-dev-setup)
    (ocp-indent :with-dev-setup)
    (merlin :with-dev-setup)
    (ocaml-lsp-server :with-dev-setup)))
    
