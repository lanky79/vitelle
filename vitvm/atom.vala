/*
 * @(#) atom.vala                                     0.1.3    03/12/2026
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
 * Atom
 *
 *   This struct is the one that holds the vm values.
 *
 * @version 0.1.3
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-12-03(0.1.3) minor improvement in to_string, to correctly format doubles
 *   2026-11-27(0.1.2) switched to gpl3
 *   2026-11-07(0.1.1) no code changes, review
 *   2026-11-06(0.1.0) *** API CHANGE *** removed long management, now the internal
 *                     64 bits field is called as_double, int32 are needed for the VCPU
 *                     so we need an helper for them.
 *                     removed get_double because we can access the field.
 *                     added clear.
 *                     Gone beta, this is feature complete for Vitelle!
 *   2026-11-06(0.0.5) a C1316 vertical implementation for Vitelle: no need for longs
 *   2026-06-05(0.0.4) we store int,long,doubles in a uint64 using type punning
 *   2026-06-05(0.0.3) inlined the static methods, reordered the types in a 
 *                     more logical way.
 *   2026-03-26(0.0.2) after many tries to make this a SimpleType
 *                     that in tests could be faster, I reverted
 *                     back to the original because of compilation errors
 *                     and the need to use unowned or weak in the SimpleType.
 *   2026-03-22(0.0.1) first documented version
 * @notes
 *   It's slow because it allocates on the heap.
 *   This is caused because the struct has strings/objects
 *   we could make it faster by saving here a pointer to the object
 *   we must be sure to safely free then...
 */

[CCode (cname = "uint8_t")]
public enum AtomType { INT, DOUBLE, STRING, OBJECT }

public struct Atom {
  public static inline Atom by_int(int32 value) {
    Atom atom = Atom();
    atom.type = AtomType.INT;
    atom.as_double = value;
    return atom;
  }
  public static inline Atom by_double(double value) {
    Atom atom = Atom();
    atom.type = AtomType.DOUBLE;
    atom.as_double = value;
    return atom;
  }
  public static inline Atom by_string(string value) {
    Atom atom = Atom();
    atom.type = AtomType.STRING;
    atom.as_string = value;
    return atom;
  }
  public static inline Atom by_object(Object value) {
    Atom atom = Atom();
    atom.type = AtomType.OBJECT;
    atom.as_object = value;
    return atom;
  }
  public AtomType type;
  public double as_double;
  public string as_string;
  public Object as_object;
  public inline int32 get_int() { 
    return (int32) as_double;
  }
  public inline void clear() {
    type = AtomType.DOUBLE;
    as_double = 0.0;
    as_string = null;
    as_object = null;
  }
  public string to_string() {
    switch(type) {
      case INT: return get_int().to_string();
      case DOUBLE: return "%.17g".printf(as_double);
      case STRING: return as_string;
      case OBJECT: return "<OBJECT>";
      default: return "<UNKNOWN>";
    }
  }
}
