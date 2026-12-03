/*
 * @(#) frame.vala                                    0.1.2    03/12/2026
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
 * Frame
 *
 *   C1316 internal hash table.
 *
 * @version 0.1.2
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-12-03(0.1.2) added a comment to say that int32.min
 *                     cannot be used for a key.
 *   2026-11-27(0.1.1) switched to gpl3
 *   2026-11-07(0.1.0) gone beta, removed unused features like yields
 *                     and signals, because we do not use them here.
 *   2026-11-06(0.0.10) adapting to c1316 0.0.140
 *   2026-07-31(0.0.9) now we store also the operand stack length
 *   2026-07-28(0.0.8) renamed level to depth
 *   2026-07-27(0.0.7) no more LoopJump/Signal, kept only Signal
 *                     no more CallFrame.
 *   2026-07-23(0.0.6) Signal initialized to -1.
 *   2026-07-23(0.0.5) removed LoopFrame, just like in c#
 *   2026-07-21(0.0.4) we have Signal instead of a new array
 *   2026-07-21(0.0.3) LoopJump is a struct right now.
 *   2026-07-20(0.0.2) bringing in sync with c# code
 *   2026-03-24(0.0.1) first documented version
 * @notes
 *   no freeze, no isCaptured, because this mini-vm
 *   doesn't implement these features.
 *   No signals, no yields.
 */
public class Frame {
  /*
   * Reserved sentinel.
   * Compiler must never emit this key.
   */
  private const int EMPTY_SENTINEL = -2147483648;
  private const double MAX_LOAD_THRESHOLD = 0.75;
  private const int CAPACITY = 16; // grows with powers of two;
  private int mask = CAPACITY - 1;
  private int exp = 4; // 2^4 == 16
  private int max_load = (int)(CAPACITY * MAX_LOAD_THRESHOLD) - 1;
  public int[] keys;
  public Atom[] values;
  public int length = 0;
  public uint8 mode = 0;
  public Frame? parent = null;
  public Frame() {
    keys = new int[CAPACITY];
    values = new Atom[CAPACITY];
    for(int i = 0; i < keys.length; ++i) {
      keys[i] = EMPTY_SENTINEL;
    }
  }
  private inline uint32 lookup(int key, out bool is_new) {
    uint32 index = (uint32) (key & mask);
    while(true) {
      int supposedKey = keys[index];
      if (supposedKey == EMPTY_SENTINEL) {
        is_new = true;
        return index;
      }
      if (supposedKey == key) {
        is_new = false;
        return index;
      }
      index = (uint32) ((index + 1) & mask);
    } 
  }
  public inline void clear() {
    int len = keys.length;
    for(int i = 0; i < len; ++i) {
      keys[i] = EMPTY_SENTINEL;
      values[i].clear();
    }
    length = 0;
  }
  public inline bool contains_key(int key) {
    bool is_new = false;
    lookup(key, out is_new);
    return !is_new;
  }
  public inline bool try_get_value(int key, out Atom value) {
    bool is_new = false;
    uint32 index = lookup(key, out is_new);
    if (is_new) {
      value = Atom.by_double(0.0);
      return false;
    }
    value = values[index];
    return true;
  }
  public inline bool try_set_value(int key, Atom value) {
    bool is_new = false;
    uint32 index = lookup(key, out is_new);
    if (is_new) {
      return false;
    }
    values[index] = value;
    return true;
  }
  public inline Atom get(int key) {
    bool is_new = false;
    uint32 index = lookup(key, out is_new);
    return values[index];
  }
  public inline bool set(int key, Atom value) {
    if (length > max_load) {
     int new_length = 1 << ++exp;
     mask = new_length - 1;
     max_load = (int)(new_length * MAX_LOAD_THRESHOLD) - 1;
     int[] old_keys = keys;
     int old_length = old_keys.length;
     Atom[] old_values = values;
     keys = new int[new_length];
     values = new Atom[new_length];
     for (int i = 0; i < new_length; ++i) {
       keys[i] = EMPTY_SENTINEL;
     }
     for (int i = 0; i < old_length; ++i) {
       int k = old_keys[i];
       if (k == EMPTY_SENTINEL) {
         continue;
       }
       bool discard = false;
       uint32 j = lookup(k, out discard);
       keys[j] = k;
       values[j] = old_values[i];
     }
    }
    bool is_new = false;
    uint32 index = lookup(key, out is_new);
    if (is_new) {
      length++;
      keys[index] = key;
      values[index] = value;
      return true;
    }
    values[index] = value;
    return false;
  }
  public void Reset() {
    clear();
    mode = 0;
    parent = null;
  }
}
