import type { Address } from "viem";
import { Sparkles } from "lucide-react";
import { SuyaCountdown936eAbi, SuyaCountdown936eAddress } from "../contracts";
import { chain, publicClient } from "../lib/chain";
import { G, P, T, day, left, many, none, same, who, type Act, type Ctx, type Product, type View } from "../studio/kit";

const address = SuyaCountdown936eAddress[chain.id];
const load = (user: Address) => publicClient.readContract({ address: address!, abi: SuyaCountdown936eAbi, functionName: "look", args: [user], authorizationList: undefined });
type Data = Awaited<ReturnType<typeof load>>;
const COLOURS = ["#ffe38f", "#ff9ec4", "#8fd8ff", "#b6f2b0", "#ffffff"];
const sample: Data = { time: T, title: "Our album drops", opens: T + 97000n, lit: 38n, sparks: 0n, mine: 0n, stars: Array.from({ length: 26 }, (_, i) => ({ id: BigInt(38 - i), who: P(i + 2), wish: "I hope it’s loud", colour: i % 5, sparks: 0n })) };

function view({ d, me, boss, now }: Ctx<Data>): View {
  const set = d.opens > 0n, open = set && now >= Number(d.opens);
  const plan: Act = { label: set ? "Change the night" : "Set the night", done: "The countdown is on", method: "setNight", fields: [{ key: "title", label: "What are you launching?", kind: "text", hint: "Our album drops" }, { key: "hours", label: "When", kind: "pick", start: "72", options: [["1", "In an hour"], ["24", "Tomorrow, this time"], ["72", "In 3 days"], ["168", "In a week"], ["720", "In 30 days"]] }], args: (f) => [f.text("title"), BigInt(now) + f.int("hours") * 3600n] };
  return {
    scene: <div className="sky"><svg viewBox="0 0 440 330" role="img" aria-label={d.lit + " stars in the sky"}>{Array.from({ length: 50 }, (_, i) => <circle key={"b" + i} cx={i * 97 % 440} cy={i * 61 % 230} r=".9" fill="#fff" opacity=".5" />)}
      {d.stars.map((s) => { const n = Number(s.id), x = 24 + n * 211 % 389, y = 22 + n * 101 % 173, r = 6 + Math.min(6, Number(s.sparks)); return <g className="star" key={n} style={{ animationDelay: n % 7 * .4 + "s" }} transform={"translate(" + x + " " + y + ")"}><circle r={r * 1.9} fill={COLOURS[s.colour]} opacity=".18" /><path d={"M0-" + r + "L" + r * .28 + "-" + r * .28 + " " + r + " 0 " + r * .28 + " " + r * .28 + " 0 " + r + "-" + r * .28 + " " + r * .28 + "-" + r + " 0-" + r * .28 + "-" + r * .28 + "z"} fill={COLOURS[s.colour]} />{d.mine === s.id && <circle r={r * 2.2} fill="none" stroke="#fff" strokeWidth="1.5" />}</g>; })}
      <path d="M0 262q60-40 120-14t110-10 90 12 120-20v100H0z" fill="#0b0e2b" />{open && [90, 220, 350].map((x, i) => <g key={x} stroke={COLOURS[i]} strokeWidth="3" strokeLinecap="round">{Array.from({ length: 10 }, (_, k) => { const a = k * Math.PI / 5; return <path key={k} d={"M" + (x + Math.cos(a) * 12) + " " + (86 + i * 22 + Math.sin(a) * 12) + "L" + (x + Math.cos(a) * 30) + " " + (86 + i * 22 + Math.sin(a) * 30)} className="burst" style={{ animationDelay: i * .5 + "s" }} />; })}</g>)}</svg>
      <div className="clock"><b>{!set ? "Pick a night" : open ? "It’s live" : left(d.opens, now)}</b>{d.title || "The sky is waiting"}</div></div>,
    stats: [["Stars lit", String(d.lit)], ["Sparks sent", String(d.sparks)], ["Opens", set ? day(d.opens) : "Not set"]],
    title: !set ? (boss ? "Set your launch night" : "The night isn’t set yet") : open ? "Every wish is open" : d.mine ? "Your star is up there" : "Light your star",
    text: !set ? "Name it and pick when the wishes open." : open ? "Read them below, and send a spark to the ones you love." : d.mine ? "Bring a friend before the clock runs out. The one with a ring is yours." : "One star and one wish each. Nobody reads it here until the clock hits zero.",
    acts: [!set && boss && plan, set && !open && !d.mine && { label: "Light my star", done: "Your star is up", method: "lightStar", fields: [{ key: "wish", label: "Your wish", kind: "text", hint: "I hope it’s loud" }, { key: "colour", label: "Star colour", kind: "pick", start: "0", options: [["0", "Gold"], ["1", "Pink"], ["2", "Blue"], ["3", "Green"], ["4", "White"]] }], args: (f) => [f.text("wish"), Number(f.int("colour"))] }, set && !open && boss && d.lit === 0n && plan],
    list: { title: open ? "The wishes" : "In the sky", empty: "No stars yet. Light the first one.", cards: d.stars.slice(0, 20).map((s) => ({ id: String(s.id), title: open || d.mine === s.id ? s.wish : "Sealed wish", note: who(s.who, me), value: s.sparks ? many(s.sparks, "spark") : undefined, tag: open ? undefined : "Star " + s.id,
      acts: [!same(s.who, me) && { label: "Send a spark", done: "Spark sent", method: "sendSpark", args: () => [s.id], spend: G(5), say: "5 G$ goes straight to the person who lit this star." }] })) },
  };
}

export const product: Product<Data> = { address, abi: SuyaCountdown936eAbi, icon: Sparkles, load, sample, view,
  layout: [["night",["scene","words"]],["hill",["picture","next","extra","stats","list","how"]]],
  how: [
  "You name the launch and pick the night.",
  "Everyone gets one star and one wish.",
  "Wishes stay covered in the app until the clock hits zero.",
  "Send a spark to any star, sealed or open. 5 G$ goes straight to whoever lit it."
] };
