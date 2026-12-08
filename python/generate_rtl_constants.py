from pathlib import Path
from constants import RC_EXT, RC_INT

PROJECT_DIR = Path(__file__).resolve().parent.parent
RTL_DIR = PROJECT_DIR / "rtl"
TB_DIR = RTL_DIR / "testbench"

assert len(RC_EXT) == 8, "RC_EXT must contain 8 rows"
assert all(len(row) == 3 for row in RC_EXT), "RC_EXT rows must have 3 values"
assert len(RC_INT) == 56, "RC_INT must contain 56 values"

round_constants = (
    RC_EXT[:4]
    + [[value, 0, 0] for value in RC_INT]
    + RC_EXT[4:]
)

assert len(round_constants) == 64

rtl_lines = [
    "module poseidon2_round_constants (",
    "    input wire [5:0] round_index,",
    "    output reg [253:0] rc0,",
    "    output reg [253:0] rc1,",
    "    output reg [253:0] rc2",
    ");",
    "",
    "    always @* begin",
    "        rc0 = 254'd0;",
    "        rc1 = 254'd0;",
    "        rc2 = 254'd0;",
    "",
    "        case (round_index)"
]

for index, row in enumerate(round_constants):
    values = [f"254'h{value:064x}" for value in row]
    rtl_lines.extend([
        f"            6'd{index}: begin",
        f"                rc0 = {values[0]};",
        f"                rc1 = {values[1]};",
        f"                rc2 = {values[2]};",
        "            end"
    ])

rtl_lines.extend([
    "            default: begin",
    "                rc0 = 254'd0;",
    "                rc1 = 254'd0;",
    "                rc2 = 254'd0;",
    "            end",
    "        endcase",
    "    end",
    "",
    "endmodule"
])

RTL_DIR.mkdir(exist_ok=True)

rtl_path = RTL_DIR / "poseidon2_round_constants.v"
rtl_path.write_text("\n".join(rtl_lines) + "\n", encoding="ascii")

tb_lines = [
    "module tb_poseidon2_round_constants;",
    "",
    "    reg [5:0] round_index;",
    "    wire [253:0] rc0, rc1, rc2;",
    "",
    "    poseidon2_round_constants uut (",
    "        .round_index(round_index),",
    "        .rc0(rc0),",
    "        .rc1(rc1),",
    "        .rc2(rc2)",
    "    );",
    "",
    "    initial begin"
]

for index, row in enumerate(round_constants):
    values = [f"254'h{value:064x}" for value in row]
    tb_lines.extend([
        f"        round_index = 6'd{index};",
        "        #1;",
        f"        if (rc0 !== {values[0]} ||",
        f"            rc1 !== {values[1]} ||",
        f"            rc2 !== {values[2]})",
        f'            $fatal(1, "Round {index} failed");'
    ])

tb_lines.extend([
    "",
    '        $display("All 64 round constant tests passed!");',
    "        $finish;",
    "    end",
    "",
    "endmodule"
])

tb_path = TB_DIR / "tb_poseidon2_round_constants.v"
tb_path.write_text("\n".join(tb_lines) + "\n", encoding="ascii")

print("RTL round constants module generated!")
print("Total rounds:", len(round_constants))
print("External rounds:", len(RC_EXT))
print("Internal rounds:", len(RC_INT))
print("RTL file:", rtl_path)
print("Testbench file:", tb_path)
