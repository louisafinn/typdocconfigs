// #let cfg = json("<path/to/json/config>")
// #import "<path/to/library>": *

// catppuccin setup
#import "@preview/catppuccin:1.1.0": catppuccin,flavors,get-flavor
#show: if cfg.flavour != "" { catppuccin.with(cfg.flavour) } else { it => it }
#let _getcol(c) = get-flavor(cfg.flavour).colors.at(c).rgb
#let (
  rosewater, flamingo, pink, mauve, red, maroon, peach, yellow, 
  green, teal, sky, sapphire, blue, lavender, text, subtext1, 
  subtext0, overlay2, overlay1, overlay0, surface2, surface1, 
  surface0, base, mantle, crust, text_, dblue, orange, gray
) = if cfg.flavour != "" {
  (
    get-flavor(cfg.flavour).colors.map(v => v.rgb) + (
      text_: text, dblue: _getcol("blue").saturate(10%),
      orange: _getcol("peach"), gray: _getcol("subtext0")
    )
  )
} else {
  (
    rosewater: black, flamingo: black, pink: rgb("ff0099"),
    mauve: purple, red: red, maroon: maroon, peach: orange,
    yellow: yellow, green: green, teal: teal, sky: rgb("2090ff"),
    sapphire: blue, blue: blue, lavender: purple, text: black,
    subtext1: gray, subtext0: gray.darken(75%), overlay2: gray,
    overlay1: gray, overlay0: gray, surface2: gray,
    surface1: gray, surface0: gray, base: white, mantle: white,
    crust: white, text_: text, dblue: rgb("0000ff"),
    orange: orange, gray: gray
  )
}
#let (black, text) = (text, text_)


// page setup
#let date = [
  // Date goes here
]
#let subj = [
  // Subject goes here
]

#set text(lang: cfg.lang)
#set page(
  paper: "a4",
  header: {
    set text(style: "italic", fill: subtext0)
    [
      /*
      #let author1 = cfg.authors.lou.name + "(" + str(cfg.authors.lou.matnum) + ")"
      #for i in range(0, author1.len()) {
        if mod(i, 2) == 0 {
          col(red)[#author1.at(i)]
        } else {
          col(green)[#author1.at(i)]
        }
      }
      */

      // #cfg.authors.author1.name (#cfg.authors.author1.matnum)
      // #cfg.authors.author2.name (#cfg.authors.author2.matnum)
      // #cfg.authors.author3.name (#cfg.authors.author3.matnum)
    ]
    h(1fr)
    [ #subj ]
    h(1fr)
    [ #date ]
    line(length: 100%, stroke: 0.5pt + subtext1)
  },
  footer: {
    set text(style: "italic", fill: subtext0)
    line(length: 100%, stroke: 0.5pt + subtext1)
     [
      // #cfg.authors.author1.name (#cfg.authors.author1.matnum)
      // #cfg.authors.author2.name (#cfg.authors.author2.matnum)
      // #cfg.authors.author3.name (#cfg.authors.author3.matnum)
    ]
    h(1fr)
    [ #subj ]
    h(1fr)
    [Seite #context {counter(page).get().first()}]
  }
)
#show link: set text(fill: blue, weight: 700)
#show link: underline
// Headers
#set heading(numbering: (..n) => {
  if cfg.headings == "Ch" {
    if n.len() == 1 [ Kapitel #numbering("1", ..n) ]
    else [ Kapitel #numbering("1.I.i", ..n) ]
  } else if cfg.headings == "NoCh" {
    if n.len() == 1 [ #numbering("1", ..n) ]
    else [ #numbering("1.I.i", ..n) ]
  } else if cfg.headings == "Task" {
    if n.len() == 1 [ Aufgabe #numbering("1", ..n) ]
    else [ Aufgabe #numbering("1.I.i", ..n) ]
  }
})
#let firstTask = 1
#counter(heading).update(firstTask - 1)

// Document starts here:
// ----------------------------------------------------------------------------------

