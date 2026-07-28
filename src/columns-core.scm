;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; columns-core.scm - pure column arithmetic for the same-line and anchored
;;; motions.
;;;
;;; Offsets are char indices into the document. `line-start` is the first char
;;; of a line; `line-last` is the last char that still belongs to it, which is
;;; the newline where there is one and the final char of the document
;;; otherwise. On an empty line the two are equal.

(provide
  same-line-step
  anchored-column
  following-newlines?
  vertical-state-valid?
  goal-column-for
  cursor-of
  head-for
  extend-head)

;; One character left or right, clamped so the cursor never leaves the line.
(define (same-line-step pos line-start line-last dir)
  (let ([target (+ pos dir)])
    (if (or (< target line-start) (> target line-last)) pos target)))

;; Helix ranges are half-open, so a cursor resting on char N is (N, N+1) and
;; the head is one past the character under the cursor. These three convert
;; between that representation and a plain char offset. Reading the head as the
;; cursor position makes a one-character motion move two, because Helix widens
;; the empty range it gets handed back.

;; The char the cursor is actually on.
(define (cursor-of anchor head)
  (if (> head anchor) (- head 1) head))

;; The head a one-character cursor on `pos` needs.
(define (head-for pos)
  (+ pos 1))

;; The head that extends `anchor` to cover `pos`, in either direction.
(define (extend-head anchor pos)
  (if (>= pos anchor) (+ pos 1) pos))

;; Whether the cursor should be treated as following newlines rather than
;; avoiding them.
;;
;; An empty line holds exactly one position, so sitting on it carries no
;; information either way: whatever the cursor was doing before still stands.
;; Re-deriving this from position alone would make newline-following stick the
;; moment the cursor crossed a blank line.
(define (following-newlines? line-start line-last pos previous)
  (if (= line-start line-last) previous (= pos line-last)))

;; State carried between consecutive vertical moves, as (position goal-column
;; following-newlines?). Helix keeps a goal column in the view and does not
;; expose it, so a run of vertical moves has to remember its own or crossing a
;; blank line would reset the column to 0.
;;
;; It is only trusted when the cursor is still exactly where the last vertical
;; move left it. Anything else means the user moved by other means and both the
;; column and the newline habit are stale.
(define (vertical-state-valid? remembered pos)
  (and (list? remembered) (= (car remembered) pos)))

(define (goal-column-for pos line-start remembered)
  (if (vertical-state-valid? remembered pos)
    (list-ref remembered 1)
    (- pos line-start)))

;; Where a vertical move should land on the target line.
;;
;; `goal-col`     the column the cursor is trying to keep
;; `on-newline?`  the cursor was sitting on a newline before the move
;; `empty?`       the target line holds nothing but its newline
;;
;; A cursor already on newlines stays on them. Otherwise it takes the goal
;; column, unless that is the newline, in which case it steps one left. Empty
;; lines are exempt because there is no other position available.
(define (anchored-column line-start line-last goal-col on-newline? empty?)
  (cond
    [empty? line-start]
    [on-newline? line-last]
    [else
      (let ([target (+ line-start goal-col)])
        (if (>= target line-last)
          (max line-start (- line-last 1))
          target))]))
