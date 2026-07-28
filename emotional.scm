;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; emotional.scm - entry point.
;;;
;;;   (require "emotional.hx/emotional.scm")
;;;
;;; in ~/.config/helix/init.scm makes every command below typable.

(require "emotional.hx/src/lines.scm")
(require "emotional.hx/src/columns.scm")
(require "emotional.hx/src/words.scm")
(require "emotional.hx/src/pairs.scm")

(provide
  move_lines_up
  move_lines_down
  move_same_line_char_left
  move_same_line_char_right
  extend_same_line_char_left
  extend_same_line_char_right
  append_mode_same_line
  move_anchored_line_up
  move_anchored_line_down
  extend_anchored_line_up
  extend_anchored_line_down
  sweep_next_word_start
  sweep_prev_word_start
  sweep_next_word_end
  sweep_next_long_word_start
  sweep_prev_long_word_start
  sweep_next_long_word_end
  match_inside_next
  match_around_next
  match_inside_prev
  match_around_prev)
