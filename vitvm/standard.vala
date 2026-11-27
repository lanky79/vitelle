/*
 * @(#) standard.vala                                 0.0.10   10/11/2026
 *
 * C1316 Execution Engine
 * 
 * Copyright (C) 2025-2026 Alberto Innocenti <lanky at tiscali dot it>
 * 
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 * 
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>
 */

/*
 * Standard
 *
 *   Vitelle standard library.
 *
 * @version 0.0.10
 * @status  alpha
 * @author  Alberto Innocenti
 * @changelog
 *   2026-11-10(0.0.10) added flush stdout, adapted to libconsole changes, 
 *                      coded print_code in vala
 *   2026-11-06(0.0.9) now we have a coherent set of low level api
 *   2026-11-06(0.0.8) the full FPU has been coded, the other methods
 *                     are specific for this runtime.
 *   2026-07-30(0.0.7) this is a partial implementation of the Cencio
 *                     standard library, the c1316 core functions needed
 *                     for the ALU/FPU live in directly in the vm.
 *   2026-07-30(0.0.6) c1316 vs cencio, reordered the methods.
 *   2026-07-28(0.0.5) renamed real.* to the ones documented sub,mul...
 *   2026-06-04(0.0.4) adapted to changes in NativeMethod, 
 *                     now the stack arrives
 *   2026-04-20(0.0.3) bugfix in getline, it was set to echo off.
 *   2026-04-16(0.0.2) added ord/chr
 *   2026-03-26(0.0.1) first documented version
 * @notes
 *   nothing
 */
public class Standard {
  public static Atom real_add(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double + stack.content[sp + 1].as_double); }
  public static Atom real_sub(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double - stack.content[sp + 1].as_double); }
  public static Atom real_mul(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double * stack.content[sp + 1].as_double); }
  public static Atom real_div(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double / stack.content[sp + 1].as_double); }
  public static Atom real_mod(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double % stack.content[sp + 1].as_double); }
  public static Atom real_eq(Vec stack, int sp, int count) { return Atom.by_int(stack.content[sp].as_double == stack.content[sp + 1].as_double ? 1 : 0); }
  public static Atom real_ne(Vec stack, int sp, int count) { return Atom.by_int(stack.content[sp].as_double != stack.content[sp + 1].as_double ? 1 : 0); }
  public static Atom real_lt(Vec stack, int sp, int count) { return Atom.by_int(stack.content[sp].as_double < stack.content[sp + 1].as_double ? 1 : 0); }
  public static Atom real_le(Vec stack, int sp, int count) { return Atom.by_int(stack.content[sp].as_double <= stack.content[sp + 1].as_double ? 1 : 0); }
  public static Atom real_gt(Vec stack, int sp, int count) { return Atom.by_int(stack.content[sp].as_double > stack.content[sp + 1].as_double ? 1 : 0); }
  public static Atom real_ge(Vec stack, int sp, int count) { return Atom.by_int(stack.content[sp].as_double >= stack.content[sp + 1].as_double ? 1 : 0); }
  public static Atom real_by_int(Vec stack, int sp, int count) { return Atom.by_double((double)stack.content[sp].get_int()); }
  public static Atom real_to_int(Vec stack, int sp, int count) { return Atom.by_int((int)stack.content[sp].as_double); }
  public static Atom math_power(Vec stack, int sp, int count) { return Atom.by_double(Math.pow(stack.content[sp].as_double, stack.content[sp + 1].as_double)); }
  public static Atom math_sqrt(Vec stack, int sp, int count) { return Atom.by_double(Math.sqrt(stack.content[sp].as_double)); }
  public static Atom math_abs(Vec stack, int sp, int count) { return Atom.by_double(Math.fabs(stack.content[sp].as_double)); }
  public static Atom math_floor(Vec stack, int sp, int count) { return Atom.by_double(Math.floor(stack.content[sp].as_double)); }
  public static Atom math_ceil(Vec stack, int sp, int count) { return Atom.by_double(Math.ceil(stack.content[sp].as_double)); }
  public static Atom math_round(Vec stack, int sp, int count) { return Atom.by_double(Math.round(stack.content[sp].as_double)); }
  public static Atom math_truncate(Vec stack, int sp, int count) { return Atom.by_double(Math.trunc(stack.content[sp].as_double)); }
  public static Atom math_sin(Vec stack, int sp, int count) { return Atom.by_double(Math.sin(stack.content[sp].as_double)); }
  public static Atom math_cos(Vec stack, int sp, int count) { return Atom.by_double(Math.cos(stack.content[sp].as_double)); }
  public static Atom math_tan(Vec stack, int sp, int count) { return Atom.by_double(Math.tan(stack.content[sp].as_double)); }
  public static Atom math_asin(Vec stack, int sp, int count) { return Atom.by_double(Math.asin(stack.content[sp].as_double)); }
  public static Atom math_acos(Vec stack, int sp, int count) { return Atom.by_double(Math.acos(stack.content[sp].as_double)); }
  public static Atom math_atan(Vec stack, int sp, int count) { return Atom.by_double(Math.atan(stack.content[sp].as_double)); }
  public static Atom math_atan2(Vec stack, int sp, int count) { return Atom.by_double(Math.atan2(stack.content[sp].as_double, stack.content[sp + 1].as_double)); }
  public static Atom math_log(Vec stack, int sp, int count) { return Atom.by_double(Math.log(stack.content[sp].as_double)); }
  public static Atom math_log10(Vec stack, int sp, int count) { return Atom.by_double(Math.log10(stack.content[sp].as_double)); }
  public static Atom math_exp(Vec stack, int sp, int count) { return Atom.by_double(Math.exp(stack.content[sp].as_double)); }
  public static Atom math_pi(Vec stack, int sp, int count) { return Atom.by_double(Math.PI); }
  public static Atom math_sinh(Vec stack, int sp, int count) { return Atom.by_double(Math.sinh(stack.content[sp].as_double)); }
  public static Atom math_cosh(Vec stack, int sp, int count) { return Atom.by_double(Math.cosh(stack.content[sp].as_double)); }
  public static Atom math_tanh(Vec stack, int sp, int count) { return Atom.by_double(Math.tanh(stack.content[sp].as_double)); }
  public static Atom math_nan(Vec stack, int sp, int count) { return Atom.by_int(Math.isnan(stack.content[sp].as_double)); }
  public static Atom math_infinite(Vec stack, int sp, int count) { return Atom.by_int(Math.isinf(stack.content[sp].as_double)); }
  public static Atom math_finite(Vec stack, int sp, int count) { return Atom.by_int(Math.isinf(stack.content[sp].as_double != 0 && Math.isnan(stack.content[sp].as_double) != 0 ? 1 : 0)); }
  public static Atom math_deg2rad(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double * Math.PI / 180.0); }
  public static Atom math_rag2deg(Vec stack, int sp, int count) { return Atom.by_double(stack.content[sp].as_double * 180.0 / Math.PI); }
  public static Atom math_e(Vec stack, int sp, int count) { return Atom.by_double(Math.E); }
  public static Atom math_tau(Vec stack, int sp, int count) { return Atom.by_double(2.0 * Math.PI); }
  public static Atom math_clamp(Vec stack, int sp, int count) { 
    double x = stack.content[sp].as_double;
    double min = stack.content[sp + 1].as_double;
    double max = stack.content[sp + 2].as_double;
    return Atom.by_double(x < min ? min : x > max ? max : x ); 
  }
  public static Atom math_lerp(Vec stack, int sp, int count) { 
    double a = stack.content[sp].as_double;
    double b = stack.content[sp + 1].as_double;
    double t = stack.content[sp + 2].as_double;
    return Atom.by_double(a + (b - a) * t); 
  }
  public static Atom math_mod(Vec stack, int sp, int count) { 
    double a = stack.content[sp].as_double;
    double b = stack.content[sp + 1].as_double;
    double r = a % b;
    if (r < 0) { 
      r += b;
    }
    return Atom.by_double(r); 
  }
  public static Atom math_min(Vec stack, int sp, int count) { return Atom.by_double(double.min(stack.content[sp].as_double, stack.content[sp + 1].as_double)); }
  public static Atom math_max(Vec stack, int sp, int count) { return Atom.by_double(double.max(stack.content[sp].as_double, stack.content[sp + 1].as_double)); }


  //public static Atom math_round(Vec stack, int sp, int count) { return Atom.by_double((double)(int)stack.content[sp].as_double); }
  //public static Atom math_truncate(Vec stack, int sp, int count) { return Atom.by_double((double)(int)stack.content[sp].as_double); }
  public static Atom math_seed(Vec stack, int sp, int count) {
    Random.set_seed((int)stack.content[sp].as_double);
    return Atom.by_double(1.0);
  }
  public static Atom math_random(Vec stack, int sp, int count) { return Atom.by_double(Random.next_double()); }
  public static Atom list_make(Vec stack, int sp, int count) { return Atom.by_object(stack.clone(sp, count)); }
  public static Atom list_count(Vec stack, int sp, int count) {
    Vec vector = (Vec) stack.content[sp].as_object;
    return Atom.by_double((double)vector.length);
  }
  public static Atom list_resize(Vec stack, int sp, int count) {
    Vec vector = (Vec) stack.content[sp].as_object;
    int to = (int) stack.content[sp + 1].as_double;
    Atom value = Atom.by_double(0.0);
    if (count == 3) {
      value = stack.content[sp + 2];
    }
    int from = vector.length;
    vector.ensure(to);
    for(int i = from; i < to; ++i) { 
      vector.content[i] = value;
    }
    return stack.content[sp];
  }
  public static Atom list_select(Vec stack, int sp, int count) {
    Vec vector = (Vec) stack.content[sp].as_object;
    int index = (int)stack.content[sp + 1].as_double;
    if (index >= vector.length) {
      int from = vector.length;
      int to = index + 1;
      vector.ensure(to);
      for(int i = from; i < to; ++i) { 
        vector.content[i] = Atom.by_double(0.0);
      }
    }
    return vector.content[index];
  }
  public static Atom list_update(Vec stack, int sp, int count) {
    Vec vector = (Vec) stack.content[sp].as_object;
    int index = (int) stack.content[sp + 1].as_double;
    Atom value = stack.content[sp + 2];
    if (index >= vector.length) {
      int from = vector.length;
      int to = index + 1;
      vector.ensure(to);
      for(int i = from; i < to; ++i) { 
        vector.content[i] = Atom.by_double(0.0);
      }
    }
    vector.content[index] = value;
    return value;
  }
  public static Atom text_ord(Vec stack, int sp, int count) {
    string text = stack.content[sp].as_string;
    unichar c = '\0';
    for (int i = 0; text.get_next_char(ref i, out c);) {
      break;
    }
    int cp = (int) c;
    return Atom.by_double((double)cp); 
  }
  public static Atom text_chr(Vec stack, int sp, int count) {
    int cp = (int)stack.content[sp].as_double;
    unichar c = (unichar) cp;
    return Atom.by_string(c.to_string());
  }
  public static Atom text_split(Vec stack, int sp, int count) {
    string text = stack.content[sp].as_string;
    var vector = new Vec(8);
    if (count == 2) {
      string delimiter = stack.content[sp + 1].as_string;
      string[] parts = text.split(delimiter);
      for(int i = 0; i < parts.length; ++i) {
        vector.push(Atom.by_string(parts[i]));
      }
      return Atom.by_object(vector);
    }
    unichar c;
    for (int i = 0; text.get_next_char(ref i, out c);) {
      vector.push(Atom.by_string(c.to_string()));
    }
    return Atom.by_object(vector);
  }
  public static Atom text_join(Vec stack, int sp, int count) {
    Vec vector = (Vec) stack.content[sp].as_object;
    var builder = new StringBuilder();
    if (count == 2) {
      string connector = stack.content[sp + 1].as_string;
      for(int i = 0; i < vector.length; ++i) {
        builder.append(vector.content[i].to_string());
        builder.append(connector);
      }
      return Atom.by_string(builder.str);
    }
    for(int i = 0; i < vector.length; ++i) {
      builder.append(vector.content[i].to_string());
    }
    return Atom.by_string(builder.str);
  }
  public static Atom text_to_real(Vec stack, int sp, int count) {
    return Atom.by_double(double.parse(stack.content[sp].as_string));
  }
  public static Atom console_print(Vec stack, int sp, int count) {
    int size = 0;
    for(int i = sp; i < sp + count; i++) {
      string value = stack.content[i].to_string();
      stdout.printf(value);
      size += value.length;
    }
    stdout.flush();
    return Atom.by_int(size);
  }
  public static Atom console_print_code(Vec stack, int sp, int count) {
    int cp = (int) stack.content[sp].as_double;
    stdout.printf("%lc", (unichar) cp);
    stdout.flush();
    return Atom.by_double(cp);
  }
  public static Atom console_get_line(Vec stack, int sp, int count) {
    Console.disable_raw();
    Atom atom = Atom.by_string(stdin.read_line());
    Console.enable_raw();
    return atom;
  }
  public static Atom console_get_code(Vec stack, int sp, int count) {
    int mask = (int)stack.content[sp].as_double;
    return Atom.by_double((double) Console.get_code(mask));
  }
}
