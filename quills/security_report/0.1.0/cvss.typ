// The form of a CVSS vector: its version, and whether each metric is one that version has, holds a
// value it allows and stands once, with none of the base metrics missing. It works out no score.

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
}
