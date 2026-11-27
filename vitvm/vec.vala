/*
 * @(#) vec.vala                                      0.1.1    27/11/2026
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
 * Vec
 *
 *   C1316 dynamic array.
 *
 * @version 0.1.1
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-11-27(0.1.1) switched to gpl3
 *   2026-11-07(0.1.0) gone beta, no code changes.
 *   2026-11-06(0.0.6) *** API CHANGE *** added trucate, removed shrink
 *   2026-11-06(0.0.5) Vec accepts capacity, adapting to C1316 0.0.140
 *   2026-07-20(0.0.4) bugfix in clone, *** API CHANGE *** added peek.
 *   2026-06-04(0.0.3) *** API CHANGE *** clone needs offset and count
 *                     added shrink.
 *   2026-03-26(0.0.2) this is no more a generic type,
 *                     performance improves.
 *   2026-03-22(0.0.1) first documented version
 * @notes
 *   nothing
 */
public class Vec : Object {
  public Atom[] content;
  public int length;
  public Vec(int capacity) {
    content = new Atom[capacity];
    length = 0;
  }
  private Vec.byContentAndLength(Atom[] _content, int _length) {
    content = _content;
    length = _length;
  }
  public Vec clone(int offset, int count) {
    Atom[] new_content = new Atom[count];
    for(int i = offset, j = 0; j < count; ++i, ++j) {
      new_content[j] = content[i];
    }
    return new Vec.byContentAndLength(new_content, count);
  }
  public void ensure(int value) {
    if(value > content.length) {
      content.resize(value);
    }
    length = value;
  }
  /*
   * we need the loop in order to correctly refcount
   * the objects that we don't need anymore.
   */
  public void clear() {  
    for(int i = 0; i < length; ++i) {
      content[i].clear();
    }
    length = 0;
  }
  public inline void push(Atom value) {
    if (length >= content.length) {
      content.resize(content.length * 2 + 1);
    }
    content[length++] = value;
  }
  public inline Atom pop() {
    Atom item = content[--length];
    content[length].clear(); // help the ref counter
    return item;
  }
  public inline void truncate(int new_length) {
    for(int i = length - 1; i >= new_length; i--) {
      content[i].clear();
    }
    length = new_length;
  }
  public inline Atom peek() {
    return content[length - 1];
  }
}
