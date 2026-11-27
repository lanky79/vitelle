/*
 * @(#) list.vala                                     0.1.1    27/11/2026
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
 * List
 *
 *   A generic vector.
 *
 * @version 0.1.1
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-11-27(0.1.1) switched to gpl3
 *   2026-11-07(0.1.0) gone beta, no code changes.
 *   2026-11-06(0.0.2) We need a light generic vector, bugfix in clear and pop
 *                     we avoid a memory leak now.
 *   2026-03-22(0.0.1) first version, this was "Vec"
 * @notes
 *   nothing
 */
public class List<T> {
  private const int CAPACITY = 8;
  public T[] content;
  public int length;
  public List() {
    content = new T[CAPACITY];
    length = 0;
  }
  private List.byContentAndLength(T[] _content, int _length) {
    content = _content;
    length = _length;
  }
  public void ensure(int value) {
    if(value > content.length) {
      content.resize(value);
    }
    length = value;
  }
  public List<T> clone() {
    T[] new_content = new T[length];
    for(int i = 0; i < length; ++i) {
      new_content[i] = content[i];
    }
    return new List<T>.byContentAndLength(new_content, length);
  }
  public void push(T value) {
    if (length >= content.length) {
      content.resize(content.length * 2);
    }
    content[length++] = value;
  }
  public void clear() {  
    for(int i = 0; i < length; ++i) {
      content[i] = null;
    }
    length = 0;
  }
  public T pop() {
    T item = content[--length];
    content[length] = null;
    return item;
  }
}
