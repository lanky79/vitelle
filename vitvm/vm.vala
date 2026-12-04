/*
 * @(#) vm.vala                                       0.1.1    04/12/2026
 *
 * Vitvm
 *
 * Copyright (C) 2025-2026 Alberto Innocenti <lanky at tiscali dot it>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

/*
 * VirtualMachine
 *
 *   The vm and entry point.
 *
 * @version 0.1.1
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-12-04(0.1.1) added math sign,log2,hypot
 *   2026-12-03(0.1.0) finally gone beta
 *   2026-12-03(0.0.24) full review, bugfix in stdlib, documented VAR_ARGS.
 *   2026-12-03(0.0.23) improved console interaction: is safer now.
 *                      Finally handled signals. Checked that the header is CXE08VT.
 *   2026-11-28(0.0.22) finally we can have command line args, added text_by_real
 *   2026-11-27(0.0.21) switched to gpl3
 *   2026-11-10(0.0.20) libconsole review
 *   2026-11-07(0.0.19) a stripped down vm that supports only the opcodes
 *                      needed by Vitelle
 *   2026-11-06(0.0.18) ready for b64 strings e for linesafe strings
 *   2026-11-06(0.0.17) added suspend, control, adapted hlt to 0.0.140
 *                      xnr uses int now breaking stuff, real moved to standard.
 *                      sys is fine, psh, pop unchanged.
 *                      jmp, jms adapted: the latter breaks code because expects an int
 *                      brf,brt adapted: breaking changes
 *   2026-11-06(0.0.16) A minimal port of C1316 to vala in order to
 *                      execute the vitelle language
 *   2026-07-31(0.0.15) sba/brl unwind also the operands stack.
 *   2026-07-30(0.0.14) no more SYS/SYK, changed the way methods are
 *                      resolved, now we need a stable API upfront.
 *                      Reordered data types.
 *                      Included here the ALU/FPU methods because they are part
 *                      of the C1316 execution engine.
 *                      As today the vala port is 100% C1316 compliant and
 *                      partially Cencio compliant.
 *   2026-07-28(0.0.13) renamed SYL to SMR, renamed level to depth
 *   2026-07-26(0.0.12) starting to separate cpu1316 functions: only few real
 *                      methods are supported.
 *   2026-07-23(0.0.11) removed the rv register
 *   2026-07-23(0.0.10) still a lot of changes in the isa, the last is SBA.
 *   2026-07-16(0.0.9) adapted to ISA changes, merged frm and frs.
 *   2026-06-04(0.0.8) call now looks better, after changes in the jeltz 
 *                     parser, we could make an improvement.
 *                     finally removed popArguments
 *   2026-06-04(0.0.7) syk and sys avoid popArguments, this makes
 *                     things faster.
 *                     *** API CHANGE *** NativeMethod signature changed,
 *                     now we pass the stack to the standard library.
 *   2026-04-16(0.0.6) added text_ord, text_chr
 *   2026-03-26(0.0.5) added the new vry opcode
 *   2026-03-22(0.0.4) we have the skeleton of the stdlib now
 *   2026-03-22(0.0.3) no more Gee here, no more warnings
 *   2026-03-22(0.0.2) data and code are vectors now
 *   2026-03-22(0.0.1) first documented version
 * @notes
 *   These are the opcodes used by Vitelle.
 *   HLT
 *   XNR
 *   SYS
 *   PSH
 *   POP
 *   JMP
 *   JMS
 *   BRF
 *   BRT
 *   VRM
 *   VRS
 *   VRG
 */
public errordomain VirtualMachineError {
  INVALID_HEADER,
  INVALID_INPUT,
  INVALID_TYPE,
  INVALID_INSTRUCTION,
  INVALID_OPERAND,
  INVALID_BREAK,
  INVALID_METHOD
}
public class VirtualMachine {
  public const string VERSION = "0.1.1";
  public const uint8 FRAME_CALL = 1;
  public const uint8 FRAME_LOOP = 2;
  public const int VAR_BRANCH = -2;
  public const int VAR_OUT = -1;
  private const int VAR_ARGS = 3;
  public static string lineSafeDecode(string value) {
    return value.replace("%0", "\0").replace("%a", "\n").replace("%d", "\r").replace("%5", "%");	
  }
  public static NativeMethod[] methods = {
    Standard.real_add,
    Standard.real_sub,
    Standard.real_mul,
    Standard.real_div,
    Standard.real_mod,
    Standard.real_eq,
    Standard.real_ne,
    Standard.real_lt,
    Standard.real_le,
    Standard.real_gt,
    Standard.real_ge,
    Standard.real_by_int,
    Standard.real_to_int,
    Standard.math_power,
    Standard.math_sqrt,
    Standard.math_abs,
    Standard.math_floor,
    Standard.math_ceil,
    Standard.math_round,
    Standard.math_truncate,
    Standard.math_sin,
    Standard.math_cos,
    Standard.math_tan,
    Standard.math_asin,
    Standard.math_acos,
    Standard.math_atan,
    Standard.math_atan2,
    Standard.math_log,
    Standard.math_log10,
    Standard.math_exp,
    Standard.math_pi,
    Standard.math_sinh,
    Standard.math_cosh,
    Standard.math_tanh,
    Standard.math_nan,
    Standard.math_infinite,
    Standard.math_finite,
    Standard.math_deg2rad,
    Standard.math_rad2deg,
    Standard.math_e,
    Standard.math_tau,
    Standard.math_clamp,
    Standard.math_lerp,
    Standard.math_mod,
    Standard.math_min,
    Standard.math_max,
    Standard.math_seed,
    Standard.math_random,
    Standard.math_log2,
    Standard.math_hypot,
    Standard.math_sign,
    Standard.list_make,
    Standard.list_count,
    Standard.list_resize,
    Standard.list_select,
    Standard.list_update,
    Standard.text_ord,
    Standard.text_chr,
    Standard.text_split,
    Standard.text_join,
    Standard.text_to_real,
    Standard.text_by_real,
    Standard.console_print,
    Standard.console_print_code,
    Standard.console_get_line,
    Standard.console_get_code,
  };
  [CCode (has_target = false)]
  public delegate Atom NativeMethod(Vec stack, int offset, int count);
  // Workaround for Vala codegen issue:
  private Atom _atom_codegen_anchor;
  private Vec data;
  private List<uint32> code;
  private Vec stack;
  public Memory frames;
  private int pc = 0;
  private int rv = 0;
  private bool isRunning = false;
  public VirtualMachine() {
    data = new Vec(8);
    code = new List<uint32>();
    stack = new Vec(8);
    frames = new Memory();
  }
  private Frame makeBlockFrame() {
    return new Frame();
  }
  private void hlt(int operand) {
    suspend(operand);
  }
  private void xnr(int operand) {
    int value = stack.pop().get_int();
    Atom predicate = Atom.by_int((operand == 1 && value != 0 || operand == 0 && value == 0) ? 1 : 0);
    stack.push(predicate);
  }
  private void sys(int operand) {
    int count = operand & 0x000000ff;
    int sp = stack.length - count;
    Atom value = methods[operand >> 8](stack, sp, count);
    stack.truncate(sp);
    stack.push(value);
  }
  private void psh(int operand) {
    stack.push(data.content[operand]);
  }
  private void pop(int operand) {
    stack.pop();
  }
  private void jmp(int operand) {
    pc = operand;
  }
  private void jms(int operand) {
    pc = stack.pop().get_int();
  }
  private void brf(int operand) {
    if (stack.peek().get_int() == 0) {
      pc = operand;
    }
  }
  private void brt(int operand) {
    if (stack.peek().get_int() != 0) {
      pc = operand;
    }	  
  }
  private void vrm(int operand) throws MemoryError {
    frames.create(operand, stack.pop());
  }
  private void vrs(int operand) throws MemoryError {
    frames.update(operand, stack.pop());
  }
  private void vrg(int operand) throws MemoryError {
    stack.push(frames.read(operand));
  }
  private void wip(int operand) throws VirtualMachineError {
    throw new VirtualMachineError.INVALID_INSTRUCTION("Instruction not supported."); 
  }
  public void step(uint32 instruction) throws MemoryError, VirtualMachineError {
    uint8 opcode = (uint8)(instruction >> 27);
    int operand = (int)(instruction & 0x07ffffff);
    switch(opcode) {
      case  0: hlt(operand); break;
      case  1: wip(operand); break;
      case  2: xnr(operand); break;
      case  3: wip(operand); break;
      case  4: sys(operand); break;
      case  5: psh(operand); break;
      case  6: pop(operand); break;
      case  7: jmp(operand); break;
      case  8: jms(operand); break;
      case  9: wip(operand); break;
      case 10: wip(operand); break;
      case 11: wip(operand); break;
      case 12: brf(operand); break;
      case 13: brt(operand); break;
      case 14: wip(operand); break;
      case 15: wip(operand); break;
      case 16: wip(operand); break;
      case 17: wip(operand); break;
      case 18: wip(operand); break;
      case 19: vrm(operand); break;
      case 20: vrs(operand); break;
      case 21: vrg(operand); break;
      case 22: wip(operand); break;
      case 23: wip(operand); break;
      default: throw new VirtualMachineError.INVALID_INSTRUCTION("Unknown opcode `" + opcode.to_string() + "`, operand `" + operand.to_string() + "`."); 
    }
  }  
  private int execute() throws MemoryError, VirtualMachineError {
    while(isRunning) {
      step(code.content[pc++]);
    }
    return rv;
  }
  public void suspend(int code) {
    control(code, false);
  }
  public void control(int code, bool run) {
    rv = code;
    isRunning = run;
  }
  public int run(string[] args) throws MemoryError, VirtualMachineError {
    frames.push(makeBlockFrame());
    stack.clear();
    /*
     * at constant pool index 3, the compiler sets the name
     * for the args list.
     * Here we fill the vector.
     */
    Vec vector = new Vec(args.length - 1);
    for (int i = 1; i < args.length; ++i) {
      vector.push(Atom.by_string(args[i]));
    }
    frames.create(VAR_ARGS, Atom.by_object(vector));
    pc = 0;
    isRunning = true;
    control(0, true);
    return execute();
  }
  public void load(string path) throws VirtualMachineError {
    data.clear();
    code.clear();
    FileStream reader = FileStream.open(path, "r");
    string header = reader.read_line();
    if (header == null) {
      throw new VirtualMachineError.INVALID_HEADER("Invalid null header."); 
    }
    if (header.has_prefix("#!")) {
      header = reader.read_line();
    }
    if (header == null || !header.has_prefix("CXE8VT")) {
      throw new VirtualMachineError.INVALID_HEADER("Invalid header `" + header + "`."); 
    }
    int count = int.parse(reader.read_line());
    for(int i = 0; i < count; ++i) {
      string line = reader.read_line();	  
      uint8 atomType = 0; {
        string h = line.substring(0, 1);
        int v = 0;
        if (!int.try_parse(h, out v, null, 16)) {
          throw new VirtualMachineError.INVALID_TYPE("Invalid type `" + h + "`."); 
        }
        atomType = (uint8) v;
      }
      switch(atomType) {
        case  0: data.push(Atom.by_double(double.parse(line.substring(1)))); break;
        case  5: data.push(Atom.by_int(int.parse(line.substring(1)))); break;
        case 14: data.push(Atom.by_string(lineSafeDecode(line.substring(1)))); break;
        default: throw new VirtualMachineError.INVALID_TYPE("Invalid type `" + atomType.to_string() + "`."); 
      }
    }
    string? instruction;
    while ((instruction = reader.read_line()) != null) {
      uint8 opcode = (uint8) ((int)instruction.substring(0, 1).get_char(0) - 36);
      int operand = int.parse(instruction.substring(1));
      uint32 packed_instruction = opcode << 27 | operand;
      code.push(packed_instruction);
    }
  }
}
int main (string[] args) {
  if (args.length < 2) {
    print("Usage: vitvm file.cxe [args] - version %s \n".printf(VirtualMachine.VERSION));
    return 64;
  }
  try {
    Console.enable_raw();
    var vm = new VirtualMachine();
    vm.load(args[1]);
    vm.run(args);
    return 0;
  } catch (Error e) {
    print("Error: %s\n", e.message);
    return 64;
  } finally {
    Console.disable_raw();
  }
}

