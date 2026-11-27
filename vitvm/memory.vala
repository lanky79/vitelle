/*
 * @(#) memory.vala                                   0.1.1    27/11/2026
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
 * Memory
 *
 *   Dictionary based lookup with dynamic binding.
 *
 * @version 0.1.1
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-11-27(0.1.1) switched to gpl3
 *   2026-11-07(0.1.0) gone beta, removed unused comments.
 *   2026-11-06(0.0.5) adapting to c1316 0.0.140
 *   2026-07-23(0.0.4) removed unused comments
 *   2026-07-20(0.0.3) *** API CHANGE *** added peek and lookup
 *   2026-03-22(0.0.2) removed helper methods
 *   2026-03-22(0.0.1) first documented version
 * @notes
 *   capture won't be implemented becase this c1316 customization
 *   doesn't support closures.
 *
 *   TODO Truncate is missing
 */
public errordomain MemoryError {
  UNRESOLVED_SYMBOL,
  ALREADY_BOUND
}
public class Memory {
  public List<Frame?> stack;
  public int depth = -1;
  public Memory() {
    stack = new List<Frame?>();
  }
  public inline Frame lookup_dynamic(uint8 mode) throws MemoryError {
    Frame frame;
    for (int i = depth; i >= 0; --i) {
      frame = stack.content[i];
      if (frame.mode == mode) {
        return frame;
      }
    }
    throw new MemoryError.UNRESOLVED_SYMBOL("Unresolved frame `" + mode.to_string() + "`."); 
  }
  public inline void create(int symbol, Atom value) throws MemoryError {
    if (!stack.content[depth].set(symbol, value)) {
      throw new MemoryError.ALREADY_BOUND("Local symbol `" + symbol.to_string() + "` already bound.");
    }
  }
  public inline Atom read(int symbol) throws MemoryError {
    Frame? frame = stack.content[depth];
    Atom value;
    while (frame != null) {
      if (frame.try_get_value(symbol, out value)) {
        return value;
      }
      frame = frame.parent;
    }
    throw new MemoryError.UNRESOLVED_SYMBOL("Unresolved symbol `" + symbol.to_string() + "`.");
  }
  public inline void update(int symbol, Atom value) throws MemoryError {
    Frame? frame = stack.content[depth];
    while (frame != null) {
      if (frame.try_set_value(symbol, value)) {
        return;
      }
      frame = frame.parent;
    }
    throw new MemoryError.UNRESOLVED_SYMBOL("Unresolved symbol `" + symbol.to_string() + "`."); 
  }
  public inline void push(Frame frame) {
    depth++;
    stack.push(frame);
  }
  public inline Frame pop() {
    Frame frame = stack.pop();
    depth--;
    return frame;
  }
  public inline Frame peek() {
    return stack.content[depth];
  }
}
