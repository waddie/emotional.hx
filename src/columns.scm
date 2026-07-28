;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; columns.scm - motions that respect line boundaries.
;;;
;;; Implements helix-editor/helix#10576. The same_line commands move
;;; horizontally without wrapping onto the neighbouring line.

(require "emotional.hx/src/doc.scm")
(require "emotional.hx/src/columns-core.scm")
(require "helix/static.scm") ; range, range-anchor, range-head, insert_mode
(require "helix/misc.scm") ; set-status!

(provide
  move_same_line_char_left
  move_same_line_char_right
  extend_same_line_char_left
  extend_same_line_char_right
  append_mode_same_line
  move_anchored_line_up
  move_anchored_line_down
  extend_anchored_line_up
  extend_anchored_line_down)

;; The last char index still on this line: the newline where the line has one,
;; otherwise the final char of the document.
(define (line-last-char rope l)
  (let ([end (line-end-char rope l)]
        [start (line->char rope l)])
    (if (> end start) (- end 1) start)))

;;@doc
;; Move one character left, stopping at the start of the line.
(define (move_same_line_char_left)
  (same-line-impl -1 #false))

;;@doc
;; Move one character right, stopping at the end of the line.
(define (move_same_line_char_right)
  (same-line-impl 1 #false))

;;@doc
;; Extend one character left, stopping at the start of the line.
(define (extend_same_line_char_left)
  (same-line-impl -1 #true))

;;@doc
;; Extend one character right, stopping at the end of the line.
(define (extend_same_line_char_right)
  (same-line-impl 1 #true))

(define (same-line-impl dir extend?)
  (let* ([rope (current-rope)]
         [pr (primary-range)]
         [anchor (range-anchor pr)]
         [pos (cursor-of anchor (range-head pr))]
         [l (char->line rope pos)]
         [target (same-line-step pos
                  (line->char rope l)
                  (line-last-char rope l)
                  dir)])
    (set-range! (if extend?
                 (range anchor (extend-head anchor target))
                 (range target (head-for target))))))

;;@doc
;; Enter insert mode one character right of the cursor without crossing onto
;; the next line, the same relationship append has to move-right.
(define (append_mode_same_line)
  (let* ([rope (current-rope)]
         [pr (primary-range)]
         [pos (cursor-of (range-anchor pr) (range-head pr))]
         [l (char->line rope pos)]
         [target (same-line-step pos
                  (line->char rope l)
                  (line-last-char rope l)
                  1)])
    (set-range! (range target (head-for target)))
    (insert_mode)))

;; A line holding nothing but its newline.
(define (empty-line? rope l)
  (= (line->char rope l) (line-last-char rope l)))

;;@doc
;; Move one line up, keeping the cursor off newline characters.
(define (move_anchored_line_up)
  (anchored-impl -1 #false))

;;@doc
;; Move one line down, keeping the cursor off newline characters.
(define (move_anchored_line_down)
  (anchored-impl 1 #false))

;;@doc
;; Extend one line up, keeping the head off newline characters.
(define (extend_anchored_line_up)
  (anchored-impl -1 #true))

;;@doc
;; Extend one line down, keeping the head off newline characters.
(define (extend_anchored_line_down)
  (anchored-impl 1 #true))

;; What the last vertical move left behind: (position goal-column
;; following-newlines?), or #false when there is no run in progress. See
;; vertical-state-valid? for why it is checked against the cursor position.
(define *vertical* (box #false))

(define (anchored-impl dir extend?)
  (let* ([rope (current-rope)]
         [pr (primary-range)]
         [anchor (range-anchor pr)]
         [pos (cursor-of anchor (range-head pr))]
         [l (char->line rope pos)]
         [target-line (+ l dir)])
    (if (or (< target-line 0) (> target-line (last-line-index rope)))
      (set-status! "emotional: no line that way")
      (let* ([remembered (unbox *vertical*)]
             [valid? (vertical-state-valid? remembered pos)]
             [line-start (line->char rope l)]
             [goal-col (goal-column-for pos line-start remembered)]
             [following? (following-newlines? line-start
                          (line-last-char rope l)
                          pos
                          (if valid? (list-ref remembered 2) #false))]
             [target (anchored-column (line->char rope target-line)
                      (line-last-char rope target-line)
                      goal-col
                      following?
                      (empty-line? rope target-line))])
        (set-box! *vertical* (list target goal-col following?))
        (set-range! (if extend?
                     (range anchor (extend-head anchor target))
                     (range target (head-for target))))))))
