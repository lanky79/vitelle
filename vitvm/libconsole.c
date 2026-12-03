/*
 * @(#) libconsole.c                                  0.1.2    03/12/2026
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

#include <stdio.h>
#include <termios.h>
#include <unistd.h>
#include <locale.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>
#include <signal.h>
#include <sys/select.h>
#include <sys/ioctl.h>

/*
 * The basic console API
 *
 *   This is the implementation for the basic console API.
 *
 * @version 0.1.2
 * @status  beta
 * @author  Alberto Innocenti
 * @changelog
 *   2026-12-03(0.1.2) managed signals, added atexit,
 *                     managed an error in read.
 *                     Added is_handled, so that we install handlers only once.
 *   2026-11-27(0.1.1) gone gpl3
 *   2026-11-10(0.1.0) gone beta after review and code cleanup
 *   2026-03-26(0.0.1) first documented version
 * @notes
 *   nothing
 */

struct termios oldterm;
int is_raw = 0;
int is_handled = 0;

void disable_raw() {
  if (!is_raw) {
    return;
  }
  tcsetattr(STDIN_FILENO, TCSANOW, &oldterm);
  is_raw = 0;
}

static void signal_handler(int sig) {
  disable_raw();
  signal(sig, SIG_DFL);
  raise(sig);
}

void enable_raw() {
  if (is_raw) {
    return;
  }
  if (!is_handled) {
    atexit(disable_raw);
    signal(SIGINT,  signal_handler);
    signal(SIGTERM, signal_handler);
    signal(SIGQUIT, signal_handler);
    signal(SIGHUP,  signal_handler);
    is_handled = 1;
  }
  setlocale(LC_CTYPE, "");
  tcgetattr(STDIN_FILENO, &oldterm);
  struct termios term;
  tcgetattr(STDIN_FILENO, &term);
  term.c_lflag &= ~ICANON;
  term.c_lflag &= ~ECHO;
  term.c_cc[VMIN] = 1;
  term.c_cc[VTIME] = 0;
  tcsetattr(STDIN_FILENO, TCSANOW, &term);
  setbuf(stdin, NULL);
  is_raw = 1;
}

uint32_t utf2cp(const unsigned char *buf, int len) {
  if (len <= 0) {
    return 0;
  }
  uint32_t cp = 0;
  switch(len) {
    case 1:
      cp = buf[0];
      break;
    case 2:
      cp = ((buf[0] & 0x1F) << 6) | (buf[1] & 0x3F);
      break;
    case 3:
      cp = ((buf[0] & 0x0F) << 12) | ((buf[1] & 0x3F) << 6) | (buf[2] & 0x3F);
      break;
    case 4:
      cp = ((buf[0] & 0x07) << 18) | ((buf[1] & 0x3F) << 12) | ((buf[2] & 0x3F) << 6) | (buf[3] & 0x3F);
      break;
  }
  return cp;
}

int get_code(int mask) {
  int intercept = 1;
  int blocking = 1;
  if ((mask & 0x01) == 1) { intercept = 0; }
  if ((mask & 0x02) == 2) { blocking = 0; }
  if (!blocking) {
    int waiting;
    ioctl(STDIN_FILENO, FIONREAD, &waiting);
    if (waiting == 0) {
      return 0;
    }
  }
  struct termios term;
  tcgetattr(STDIN_FILENO, &term);
  if (intercept) {
    term.c_lflag &= ~ECHO;
  } else {
    term.c_lflag |= ECHO;
  }
  if (blocking) {
    term.c_cc[VMIN] = 1;
    term.c_cc[VTIME] = 0;
  } else {
    term.c_cc[VMIN] = 0;
    term.c_cc[VTIME] = 0;
  }
  tcsetattr(STDIN_FILENO, TCSANOW, &term);
  unsigned char buf[5] = { 0, 0, 0, 0, 0};
  ssize_t n = read(STDIN_FILENO, &buf[0], 1);
  if (n <= 0) {
    return 0;
  }
  int len = 1;
  if ((buf[0] & 0xE0) == 0xC0) {
    len = 2;
  } else if ((buf[0] & 0xF0) == 0xE0) {
    len = 3;
  } else if ((buf[0] & 0xF8) == 0xF0) {
    len = 4;
  }
  for(int i = 1; i < len; ++i) {
    if (read(STDIN_FILENO, &buf[i], 1) <= 0) {
      return 0;
    }

  }
  return utf2cp(buf, len);
}

