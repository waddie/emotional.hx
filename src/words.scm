;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; words.scm - word motions where a count selects everything swept over.
;;;
;;; Implements helix-editor/helix#1570. Each command drives the matching Helix
;;; built-in `count` times, recording the range after every hop, then sets the
;;; selection to span the first anchor and the last head. The built-ins do the
;;; word categorisation; this only changes what survives at the end.

(require "emotional.hx/src/doc.scm")
(require "emotional.hx/src/words-core.scm")
(require "helix/editor.scm") ; editor-count, set-editor-count!
(require "helix/static.scm") ; the built-in motions, range, range-anchor, range-head

(provide
  sweep_next_word_start
  sweep_prev_word_start
  sweep_next_word_end
  sweep_next_long_word_start
  sweep_prev_long_word_start
  sweep_next_long_word_end)

;;@doc
;; Move to the start of the next word, selecting every word crossed when a
;; count is given.
(define (sweep_next_word_start)
  (sweep-impl move_next_word_start))

;;@doc
;; Move to the start of the previous word, selecting every word crossed when a
;; count is given.
(define (sweep_prev_word_start)
  (sweep-impl move_prev_word_start))

;;@doc
;; Move to the end of the next word, selecting every word crossed when a count
;; is given.
(define (sweep_next_word_end)
  (sweep-impl move_next_word_end))

;;@doc
;; Move to the start of the next WORD, selecting every WORD crossed when a
;; count is given.
(define (sweep_next_long_word_start)
  (sweep-impl move_next_long_word_start))

;;@doc
;; Move to the start of the previous WORD, selecting every WORD crossed when a
;; count is given.
(define (sweep_prev_long_word_start)
  (sweep-impl move_prev_long_word_start))

;;@doc
;; Move to the end of the next WORD, selecting every WORD crossed when a count
;; is given.
(define (sweep_next_long_word_end)
  (sweep-impl move_next_long_word_end))

(define (range->pair r)
  (cons (range-anchor r) (range-head r)))

;; Drive `motion` count times, collecting the range after each hop. A hop that
;; does not move ends the loop, which is what makes an excessive count settle
;; at the buffer edge instead of spinning.
(define (collect-steps motion n)
  (let loop ([i 0] [prev (range->pair (primary-range))] [acc '()])
    (if (>= i n)
      (reverse acc)
      (begin
        (motion)
        (let ([now (range->pair (primary-range))])
          (if (equal? now prev)
            (reverse acc)
            (loop (+ i 1) now (cons now acc))))))))

(define (sweep-impl motion)
  (let* ([start (range->pair (primary-range))]
         [n (max 1 (editor-count))]
         ;; The built-in motions read the pending count themselves, so it has
         ;; to be cleared before driving them or each hop would move n words
         ;; and the loop would travel n squared.
         [_ (set-editor-count! 1)]
         [steps (collect-steps motion n)]
         [merged (sweep steps start)])
    (set-range! (range (car merged) (cdr merged)))))
