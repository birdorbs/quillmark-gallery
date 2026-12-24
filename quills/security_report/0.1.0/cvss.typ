// CVSS vectors: whether one is well formed, and what a version 3 vector scores. The equations and
// weights are those of FIRST's specifications of versions 3.0 and 3.1. Version 4.0 has no equation: its
// scores are looked up in a table, which this file does not hold.

#let base-3 = (AV: "NALP", AC: "LH", PR: "NLH", UI: "NR", S: "UC", C: "HLN", I: "HLN", A: "HLN")
#let further-3 = (
  E: "XHFPU", RL: "XUWTO", RC: "XCRU", CR: "XHML", IR: "XHML", AR: "XHML",
  MAV: "XNALP", MAC: "XLH", MPR: "XNLH", MUI: "XNR", MS: "XUC", MC: "XHLN", MI: "XHLN", MA: "XHLN",
)
#let base-4 = (AV: "NALP", AC: "LH", AT: "NP", PR: "NLH", UI: "NPA", VC: "HLN", VI: "HLN", VA: "HLN", SC: "HLN", SI: "HLN", SA: "HLN")
#let further-4 = (
  E: "XAPU", CR: "XHML", IR: "XHML", AR: "XHML",
  MAV: "XNALP", MAC: "XLH", MAT: "XNP", MPR: "XNLH", MUI: "XNPA",
  MVC: "XHLN", MVI: "XHLN", MVA: "XHLN", MSC: "XHLN", MSI: "XSHLN", MSA: "XSHLN",
  S: "XNP", AU: "XNY", R: "XAUI", V: "XDC", RE: "XLMH", U: ("X", "Clear", "Green", "Amber", "Red"),
)
#let versions = ("3.0": (base-3, further-3), "3.1": (base-3, further-3), "4.0": (base-4, further-4))

/// The version a vector names, or `none`.
#let version(vector) = {
  let found = vector.match(regex("^CVSS:(\\d+\\.\\d+)/"))
  if found != none and found.captures.first() in versions { found.captures.first() }
}

/// What is wrong with a vector, as a sentence for whoever typed it, or `none`.
#let fault(vector) = {
  let named = version(vector)
  if named == none { return "This vector does not start with a version the page knows. Start it with CVSS:3.0/, CVSS:3.1/ or CVSS:4.0/." }
  let (base, further) = versions.at(named)
  let metrics = base + further
  let seen = ()
  for part in vector.split("/").slice(1) {
    let halves = part.split(":")
    if halves.len() != 2 or halves.first() not in metrics { return "CVSS " + named + " has no metric written \"" + part + "\". Copy the vector again from the calculator." }
    let (metric, value) = halves
    let allowed = metrics.at(metric)
    if value not in if type(allowed) == str { allowed.clusters() } else { allowed } { return "In CVSS " + named + " the metric " + metric + " cannot be \"" + value + "\". Copy the vector again from the calculator." }
    if metric in seen { return "The metric " + metric + " stands twice in this vector." }
    seen.push(metric)
  }
  let missing = base.keys().filter(metric => metric not in seen)
  if missing.len() > 0 { return "This vector leaves out " + missing.join(", ") + ", which every CVSS " + named + " vector has." }
  // Version 3 takes its metrics in any order.
  let places = seen.map(metric => metrics.keys().position(key => key == metric))
  if named == "4.0" and places != places.sorted() { return "CVSS 4.0 fixes the order of its metrics, and this vector does not keep to it. Copy the vector again from the calculator." }
}

#let weights = (
  AV: (N: 0.85, A: 0.62, L: 0.55, P: 0.2),
  AC: (L: 0.77, H: 0.44),
  PR: (U: (N: 0.85, L: 0.62, H: 0.27), C: (N: 0.85, L: 0.68, H: 0.5)),
  UI: (N: 0.85, R: 0.62),
  impact: (H: 0.56, L: 0.22, N: 0),
  requirement: (X: 1, H: 1.5, M: 1, L: 0.5),
  E: (X: 1, H: 1, F: 0.97, P: 0.94, U: 0.91),
  RL: (X: 1, U: 1, W: 0.97, T: 0.96, O: 0.95),
  RC: (X: 1, C: 1, R: 0.96, U: 0.92),
)

// The smallest number of one decimal that is not less than `value`. Version 3.1 first drops what lies
// past the fifth decimal; in 3.0 only the noise of binary arithmetic is dropped.
#let round-up(value, named) = calc.ceil(calc.round(value, digits: if named == "3.1" { 5 } else { 12 }) * 10 - 1e-9) / 10

/// What a well-formed vector of version 3.0 or 3.1 scores: its `base` score, its `temporal` and
/// `environmental` ones where it holds such metrics and `none` where it does not, and `overall`, the
/// last of them that it has. `none` for a vector of another version.
#let scores(vector) = {
  let named = version(vector)
  if named not in ("3.0", "3.1") { return none }
  let typed = vector.split("/").slice(1).map(part => part.split(":")).to-dict()
  let further(metric) = typed.at(metric, default: "X")
  let modified(metric) = if further("M" + metric) != "X" { typed.at("M" + metric) } else { typed.at(metric) }

  let exploitability(at) = 8.22 * weights.AV.at(at("AV")) * weights.AC.at(at("AC")) * weights.PR.at(at("S")).at(at("PR")) * weights.UI.at(at("UI"))
  let together(at, impact) = {
    if impact <= 0 { return 0 }
    round-up(calc.min((if at("S") == "C" { 1.08 } else { 1 }) * (impact + exploitability(at)), 10), named)
  }

  let base = {
    let at(metric) = typed.at(metric)
    let loss = 1 - ("C", "I", "A").map(metric => 1 - weights.impact.at(at(metric))).product()
    together(at, if at("S") == "C" { 7.52 * (loss - 0.029) - 3.25 * calc.pow(loss - 0.02, 15) } else { 6.42 * loss })
  }
  let maturity = ("E", "RL", "RC").map(metric => weights.at(metric).at(further(metric))).product()
  let environmental = {
    let loss = calc.min(1 - (("C", "CR"), ("I", "IR"), ("A", "AR")).map(((metric, requirement)) => 1 - weights.requirement.at(further(requirement)) * weights.impact.at(modified(metric))).product(), 0.915)
    let impact = if modified("S") == "U" { 6.42 * loss } else if named == "3.0" { 7.52 * (loss - 0.029) - 3.25 * calc.pow(loss - 0.02, 15) } else {
      7.52 * (loss - 0.029) - 3.25 * calc.pow(loss * 0.9731 - 0.02, 13)
    }
    round-up(together(modified, impact) * maturity, named)
  }

  let holds(metrics) = metrics.any(metric => further(metric) != "X")
  let temporal = if holds(("E", "RL", "RC")) { round-up(base * maturity, named) }
  let environmental = if holds(further-3.keys().filter(metric => metric not in ("E", "RL", "RC"))) { environmental }
  (base: base, temporal: temporal, environmental: environmental, overall: (environmental, temporal, base).find(score => score != none))
}
