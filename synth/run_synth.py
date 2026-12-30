"""ECP5-85k synthesis + place&route of single units. A serial wrapper keeps pin count small."""
import subprocess, json, re, os
os.makedirs("synth/out", exist_ok=True)
for name, src, seq in [("field_add", "rtl/field_add.v", False), ("field_sub", "rtl/field_sub.v", False),
                       ("montgomery_fast", "rtl/field_mul_montgomery_fast.v", True)]:
    inst = ("field_mul_montgomery_fast u(.clk(clk),.rst_n(sr[508]),.start(sr[509]),.a(sr[253:0]),.b(sr[507:254]),.result(y),.busy(),.done(d));"
            if seq else f"{name} u(.a(sr[253:0]),.b(sr[507:254]),.result(y)); wire d = 1'b0;")
    open(f"synth/out/{name}_top.v", "w").write(f"""module top(input wire clk, input wire si, input wire load, output wire so);
  reg [509:0] sr; reg [254:0] out; wire [253:0] y; {'wire d;' if seq else ''}
  {inst}
  always @(posedge clk) begin
    sr <= {{sr[508:0], si}};
    out <= load ? {{d, y}} : {{out[253:0], 1'b0}};
  end
  assign so = out[254];
endmodule
""")
    o = f"synth/out/{name}"
    with open(o + "_yosys.log", "w") as f:
        subprocess.run(["yosys", "-p", f"read_verilog {src} {o}_top.v; synth_ecp5 -top top -json {o}.json; stat"], stdout=f, check=True)
    subprocess.run(["nextpnr-ecp5", "--85k", "--package", "CABGA381", "--speed", "6", "--json", o + ".json",
                    "--freq", "50", "--timing-allow-fail", "--seed", "1", "--report", o + "_report.json",
                    "--log", o + "_nextpnr.log", "--quiet"], check=True)
    log = open(o + "_nextpnr.log").read()
    print(name)
    for pat in [r"TRELLIS_COMB:.*", r"TRELLIS_FF:.*", r"MULT18X18D:.*", r"DP16KD:.*"]:
        m = re.search(pat, log); print("  ", m.group() if m else "")
    print("  ", re.findall(r"Max frequency for clock.*", log)[-1])
    cp = log[log.rfind("Critical path report for clock"):]
    print("\n".join("   " + l for l in cp.split("\n")[:5]))
    src_ends = re.findall(r"Net .*|Source .*|Setup .*", cp.split("Critical path report for cross")[0])
    print("   first/last:", src_ends[0][:110], "|", src_ends[-1][:110])
