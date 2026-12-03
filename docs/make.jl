using Documenter
using Cropbox

makedocs(
    format = Documenter.HTML(
        prettyurls = get(ENV, "CI", nothing) == "true",
        canonical = "https://cropbox.github.io/Garlic.jl/stable/",
        edit_link = "main",
        assets = ["assets/favicon.ico"],
        analytics = "UA-192782823-1",
    ),
    sitename = "Garlic.jl",
    pages = [
        "Home" => "index.md",
        "Run a Season" => "first-run.md",
        "How the Model Works" => [
            "From Weather to Bulb" => "model.md",
            "Leaf Appearance and Expansion" => "leaves.md",
            "Inside Leaf Development" => "leaf-development.md",
            "Bulb Dry Mass" => "bulb.md",
        ],
        "Configure a Run" => "configuration.md",
        "References" => "references.md",
    ],
)

deploydocs(
    repo = "github.com/cropbox/Garlic.jl.git",
    devbranch = "main",
)
