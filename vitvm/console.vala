/*
 * @(#) console.vala                                  0.1.2    27/11/2026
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
 * The basic console API
 *
 *   This is the Vala binding for the basic console API.
 *
 * @version 0.1.2
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-11-27(0.1.2) switched to gpl3
 *   2026-11-10(0.1.1) adapted to changes
 *   2026-11-07(0.1.0) gone beta, no code changes 
 *                     this is a wrapper, the business logic
 *                     lives in the c code
 *   2026-03-26(0.0.1) first documented version
 * @notes
 *   nothing
 */

[Compact]
[CCode (cname = "Console", cheader_filename = "libconsole.h")]
public class Console {
  [CCode (cname = "enable_raw")]
  public static extern void enable_raw();

  [CCode (cname = "disable_raw")] 
  public static extern void disable_raw();

  [CCode (cname = "get_code")]
  public static extern int get_code(int mask);
}

