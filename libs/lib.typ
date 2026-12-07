#import "@preview/cheq:0.4.0": checklist

#show: checklist



/*
#let col(..args) = {
  let pargs = args.pos()
  let col = if args.len() > 0 and type(pargs.last()) == color {
    pargs.pop()
  } else { dblue }

  let paint(item) = {
    if type(item) == array { // easier list printing :3
      item.map(paint).join(",")
    } else if type(item) == content {
      text(fill: col, item)
    } else {
      text(fill: col, str(item))
    }
  }

  pargs.map(paint).join(",")
}
*/



#let col(..args, content) = {
  if args.len() == 0 {
    return [#text(content, fill: blue)]
  } else if type(args.pos().last()) == color {
    let colortypeshii = args.pos().last()
    return [#text(content, fill: colortypeshii)]
  }
}


#let mod(a, b) = {
  while a > 0 {
    a = a - b
  }
  if a == 0 {
    return 0
  } else { return a +b }
}



#let header(txt, newpage: false, ..args) = context {
  if (newpage) { pagebreak() }
  let depth = if args.len() > 0 { args.at(0) } else { counter("_header").get().at(0) }
  counter("_header").update(depth)
  let col = if args.len() > 1 { args.at(1) } else { black }
  block([
    _#text(20pt - 3pt*depth, fill: col, weight: 600, txt+linebreak())_
    #v(-(22pt - 3pt*(depth+1)) - 2.2pt)
    #line(length: 100%, stroke: 0.5pt+black)
  ])
}
// ---- //
#let cg = green
#let cyel = yellow

// wahrheitstabellen helper
#let w = col(green)[$w$]
#let f = col(red)[$f$]
// this shit is vibe coded as FUCK; but it does work!
#let valtable(variablen, formel-header, formel-funktion) = {
  let n = variablen.len()
  let zeilen-anzahl = calc.pow(2, n)
  
  let header = if false {
    [$col[#variablen]$]
  } else {
    variablen.map(v => if type(v) == "string" [$col[#v]$] else [#v]) + (formel-header,)
  }
  
  let inhalt = ()
  for i in range(zeilen-anzahl) {
    let zeile = ()
    let boolean-werte = ()
    
    for j in range(n) {
      // get value true/false 
      let bit = calc.even(calc.trunc(i / calc.pow(2, n - 1 - j)))
      boolean-werte.push(bit)
      zeile.push(if bit [#w] else [#f])
    }
    
    // calculate result
    let ergebnis = formel-funktion(..boolean-werte)
    
    zeile.push(if ergebnis [#w] else [#f])
    inhalt += zeile    
  }
  
  table(
    columns: (auto,) * (n + 1),
    table.header(..header),
    ..inhalt
  )
}
#let wt(variablen, formel-header, ergebnisse) = {
  let n = variablen.len()
  let zeilen-anzahl = calc.pow(2, n)
  let header = variablen.map(v => if type(v) == "string" [$col(#v)$] else [#v]) + (formel-header,)
  
  let inhalt = ()
  for i in range(zeilen-anzahl) {
    for j in range(n) {
      let bit = calc.even(calc.trunc(i / calc.pow(2, n - 1 - j)))
      inhalt.push(if bit [#w] else [#f])
    }
    inhalt.push(ergebnisse.at(i))
  }
  
  table(
    columns: (auto,) * (n + 1),
    table.header(..header),
    ..inhalt
  )
}

// the following shit is not vibe coded!!!

// parse logical expression into token stream
#let lexer(code) = {
  let tokens = ()
  let i = 0
  let len = code.len()

  // token: (t: "[type]", value: "[optional val, e.g. var name]")
  let _ = while i < len {
    let csliced = code.slice(i)
    let char_at = csliced.slice(0, 1)

    let match = (
      // skip empty, meaningless tokens
      ((" ", "\n", "\t").contains(char_at), () => {
        (consume: 1, add: none)
      }),
      (("(", ")", ",").contains(char_at), () => {       
        (consume: 1, add: (t: char_at, v: char_at), dbg: "[matched '" + char_at + "']")
      }),
      ((csliced.starts-with("=>") or csliced.starts-with("implies")), () => {
        let consumed = if csliced.starts-with("=>") { 2 } else { 7 }
        (consume: consumed, add: (t: "IMPLICATION", v: "=>"), dbg: "[matched implication]")
      }),
      ((csliced.starts-with("or")), () => {
        (consume: 2, add: (t: "OR", v: "or"), dbg: "[matched or]")
      }),
      ((csliced.starts-with("and")), () => {
        (consume: 3, add: (t: "AND", v: "and"), dbg: "[matched and]")
      }),
      ((csliced.starts-with("not")), () => {
        (consume: 3, add: (t: "NOT", v: "not"), dbg: "[matched not]")
      }),
      ((true), () => {
        let idx = i
        while idx < len and "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"
        .contains(code.slice(idx, idx+1)) {
          idx += 1
        }
        if i == idx {
          panic("unexpected character '" + char_at + "' at index " + str(idx))
        }
        let var = code.slice(i, idx)
        let consumed = idx - i
        (consume: consumed,
          add: (t: "VAR", v: var),
          dbg: "[VARIABLE " + var + "]")
      }),
    ).find((x) => {
      x.at(0)
    }).at(1)()

    i += match.consume
    if match.add != none { tokens.push(match.add) }
    if (match.keys().contains("dbg")) {
      match.dbg
    }
  }

  tokens.push((t: "END", v: none))
  tokens
}

// parse token stream into AST :3
#let parse(tokens) = {
  let peek(p) = tokens.at(p)

  // node types
  // (t: "Var", v: "")
  // (t: "UnaryExpression", op: "not", arg: node) // allowed to be at start of token stream
  // (t: "Expression", op: "and|or|implies", l: left, r: right) // x or y, x and y
  // (t: "Function", body: node)

  let consume_expect(pos, expected_type) = {
    let token = peek(pos)
    if token.t != expected_type {
      panic("expected type " + expected_type + " got" + token.t)
    }
    (token, pos + 1)
  }

  // weak -> strong:
  // implication
  // or, and
  // primary: vars, not, ()
  let parsers = (
    "primary": (parsers, pos) => {
      let token = peek(pos)
      if token.t == "VAR" {
        return ((t: "Var", v: token.v), pos+1)
      }
      if token.t == "(" {
        // found (???) block; parse back from lowest priority
        let (bodynode, last_inner_pos) = (parsers.impl)(parsers, pos+1)
        let (_, npos) = consume_expect(last_inner_pos, ")")
        return (bodynode, npos)
      }
      if token.t == "NOT" {
        // found not ??? block; parse from primary
        let (arg_node, npos) = (parsers.primary)(parsers, pos + 1)
        let node = (t: "Unary", op: "not", arg: arg_node)
        return (node, npos)
      }
      panic("unexpected token in parser: '" + token.t + "' at " + str(pos))
    },
    "and_or": (parsers, pos) => {
      let meow = peek(pos)
      // parse strongest: primary
      let (left, cur_pos) = (parsers.primary)(parsers, pos)
      while peek(cur_pos).t == "AND" or peek(cur_pos).t == "OR" {
        let op = if peek(cur_pos).t == "OR" { "or" } else { "and" }
        let (right, npos) = (parsers.primary)(parsers, cur_pos + 1)
        left = (t: "Expr", op: op, left: left, right: right)
        cur_pos = npos
      }
      (left, cur_pos)
    },
    // weakest
    "impl": (parsers, pos) => {
      // parse 2nd weakest: and/or
      let (left, cur_pos) = (parsers.and_or)(parsers, pos)
      while peek(cur_pos).t == "IMPLICATION" {
        let (right, npos) = (parsers.and_or)(parsers, cur_pos + 1)
        left = (t: "Expr", op: "implies", left: left, right: right)
        cur_pos = npos
      }
      (left, cur_pos)
    }
  )

  let (body, absolute_end) = (parsers.impl)(parsers, 0)
  let _ = consume_expect(absolute_end, "END")

  return (t: "Fn", body: body)
}

#let generate-code2(node) = {
  if node.t == "Var" {
    return node.v
  } else if node.t == "Unary" {
    return "not (" + generate-code2(node.arg) + ")"
  } else if node.t == "Expr" {
    let left-str = generate-code2(node.left)
    let right-str = generate-code2(node.right)

    if node.op == "implies" {
      // (A => B) is equivalent to (not A or B)
      //return "not (" + left-str + ") or " + right-str
      return "(not (" + left-str + ") or " + right-str + ")"
    } else {
      return "(" + left-str + " " + node.op + " " + right-str + ")"
    }
  } else if node.t == "Fn" {
    return generate-code2(node.body)
  }

  panic("unknown AST node type: " + node.t)
}



#let evalexpr(input-code, params) = {
  let tokens = lexer(input-code)
  let ast = parse(tokens)
  let generated = generate-code2(ast)
  return eval(generated, scope: params)
}

#let emphasis(userin) = {
  [*#col(yellow)[#userin]*]
}

#let TODO(a, b) = {

  let dict = ("fin", "half")
  if a == dict.at(0) {
    return [
      #show: checklist
      #emphasis[TODO:]
      - [x] #b
    ]
  } else if a == dict.at(1) {
    return [
      #show: checklist
      #emphasis[TODO:]
      - [/] #b
    ]
  } else {
    return [
      #show: checklist
      #emphasis[TODO:]
      - [ ] #b
    ]
  } 
}

#let matrix(colora, colorb, pattern) = {

  set text(0pt)
  show "&": box(fill: rgb(colora), height: 6pt, width: 6pt)
  show "o": box(fill: rgb(colorb), height: 6pt, width: 6pt)
  
  text[#pattern]
}

#let pass(a) = {
  if a == "0" {
    return [#col(red)[Discrepancy]]
  } else if a == "1" { return [#col(green)[Pass]] }
}



