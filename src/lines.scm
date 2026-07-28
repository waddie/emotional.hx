;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; lines.scm - move the selected lines up or down, taking the selection along.
;;;
;;; Implements helix-editor/helix#4545. The whole block of lines the selection
;;; touches swaps places with its neighbour above or below. The selection is
;;; then shifted by the neighbour's length so it stays on the same text.

(require "emotional.hx/src/doc.scm")
(require "emotional.hx/src/lines-core.scm")
(require "helix/static.scm") ; range, range->from, range->to, replace-selection-with
(require "helix/misc.scm") ; set-status!

(provide
  move_lines_up
  move_lines_down)

;;@doc
;; Swap the lines the selection touches with the line above.
(define (move_lines_up)
  (move-lines-impl -1))

;;@doc
;; Swap the lines the selection touches with the line below.
(define (move_lines_down)
  (move-lines-impl 1))

(define (line-index-list start end)
  (if (> start end) '() (cons start (line-index-list (+ start 1) end))))

(define (move-lines-impl dir)
  (let* ([rope (current-rope)]
         [pr (primary-range)]
         [from (range->from pr)]
         [to (range->to pr)]
         [first-line (char->line rope from)]
         ;; A selection ending exactly on a line start does not include that
         ;; line, so step back one char before asking which line the end is on.
         [last-line (char->line rope (if (> to from) (- to 1) to))]
         [neighbour (if (> dir 0) (+ last-line 1) (- first-line 1))])
    (cond
      [(< neighbour 0) (set-status! "emotional: already at the first line")]
      [(> neighbour (last-line-index rope))
        (set-status! "emotional: already at the last line")]
      [else
        (let* ([start-line (min first-line neighbour)]
               [end-line (max last-line neighbour)]
               [region-start (line->char rope start-line)]
               [region-end (line-end-char rope end-line)]
               [lines (map (lambda (l) (line-text rope l))
                       (line-index-list start-line end-line))]
               ;; Whether the region's final line carried a newline before the
               ;; rotation. Only false at the end of a file lacking one.
               [trailing? (ends-with-newline? (line-text rope end-line))]
               [rotated (normalise-line-endings
                         (if (> dir 0)
                           (rotate-region-down lines)
                           (rotate-region-up lines))
                         trailing?)]
               [shift (let ([n (string-length (line-text rope neighbour))])
                       (if (> dir 0) n (- n)))])
          ;; replace-selection-with rewrites every non-empty range with the
          ;; same string, so the selection must be exactly the region first.
          (set-range! (range region-start region-end))
          (replace-selection-with (apply string-append rotated))
          (set-range! (range (+ (range-anchor pr) shift)
                       (+ (range-head pr) shift))))])))
