;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; words-core.scm - merge the ranges a repeated motion passes through.
;;;
;;; Helix's word motions with a count land on the nth word and discard
;;; everything crossed on the way. Keeping the first step's anchor and the last
;;; step's head selects the lot instead, so 3wd deletes three words rather than
;;; needing v3wd.

(provide sweep)

(define (pair-last lst)
  (if (null? (cdr lst)) (car lst) (pair-last (cdr lst))))

;; `steps` is the list of (anchor . head) pairs observed after each hop, in
;; order. `fallback` is used when the motion could not move at all.
(define (sweep steps fallback)
  (if (null? steps)
    fallback
    (cons (car (car steps)) (cdr (pair-last steps)))))
