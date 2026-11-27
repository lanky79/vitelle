/*
 * @(#) libconsole.h                                  0.1.1    10/11/2026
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
 * The basic console API
 *
 *   This is the header for the basic console API.
 *
 * @version 0.1.1
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-11-10(0.1.1) *** API CHANGE *** removed print_code, we can do it in vala
 *   2026-11-07(0.1.0) gone beta, this is feature complete for this project
 *   2026-03-26(0.0.1) first documented version
 * @notes
 *   nothing
 */

#ifndef CONSOLE_H

#define CONSOLE_H

void enable_raw();
void disable_raw();
int get_code(int mask);

#endif // CONSOLE_H
