#import "@preview/qooklet:0.7.2": *
#import "@preview/touying-quick:0.5.0": *
#import "@preview/keyle:0.4.0": kbd
#import "@preview/rexllent:0.4.1": xlsx-parser
#import "@preview/sicons:16.0.0": sicon-label
#import "@preview/subpar:0.2.2": grid as sgrid

#let info-skill = toml("info.toml").skill
#let info-paper = toml("info.toml").paper
#let info-tool = toml("info.toml").tool
#let info-know = toml("info.toml").knowledge
#let info-man = toml("info.toml").management

#let info-camp = toml("info.toml").camp
#let info-foreign = toml("info.toml").foreign
#let info-intel = toml("info.toml").intel

#let modtones = (
  (fill: rgb("#EAF2FF"), stroke: rgb("#BFD7FF")),
  (fill: rgb("#EAFBEA"), stroke: rgb("#A8E6A8")),
  (fill: rgb("#FFF6E0"), stroke: rgb("#FFE08A")),
  (fill: rgb("#FFEFEF"), stroke: rgb("#FFC2C2")),
  (fill: rgb("#F3EAFF"), stroke: rgb("#D6BBFF")),
)

#let modgrid(cards, inset: 8pt, radius: 16pt, width: 90%, size: 15pt) = grid(
  columns: (1fr,) * cards.len(),
  ..cards
    .enumerate()
    .map(((i, card)) => {
      let tone = modtones.at(card.at("tone", default: i))
      block(
        fill: tone.fill,
        stroke: tone.stroke,
        inset: inset,
        radius: radius,
        width: width,
      )[
        #align(center)[
          *#card.title*\
          #set text(size: size)
          #card.topic \
          #card.note
        ]
      ]
    }),
)


// 键帽序列：`Ctrl+B | Ctrl+V` 按 `|` 分成几组，组间用 `/` 连接。
#let keyseq(s) = (
  s.split("|").map(p => kbd(p.trim())).join([#h(0.25em)/#h(0.25em)])
)

// 把一份快捷键 CSV 按 `---` 行切成一张一张表（首行是表头）。
// 表已按标题拆成单独文件，这里主要给 `---` 分组的旧数据留后路。
#let keysplit(data) = {
  let pages = ()
  let cur = ()
  for r in data.slice(1) {
    if r.at(0) == "---" {
      pages.push(cur)
      cur = ()
    } else {
      cur.push(r)
    }
  }
  pages.push(cur)
  pages
}

// 三列键位表：触发键 / 功能键 / 作用。一份 CSV 一张表，表头固定三列。
#let key3(data, index: 0) = [
  #let rows = keysplit(data).at(index)
  #align(left, table(
    columns: 3,
    column-gutter: 0.6em,
    inset: 0.4em,
    align: (center + horizon, center + horizon, left + horizon),
    stroke: table-three-line(rgb("000")),
    [触发键],
    [功能键],
    [作用],
    ..rows
      .map(r => (
        keyseq(r.at(0)),
        if r.len() > 1 and r.at(1) != "" { keyseq(r.at(1)) } else { [] },
        if r.len() > 2 { r.at(2) } else { "" },
      ))
      .flatten(),
  ))
]
