;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; lines-core.scm - pure line block rearrangement.
;;;
;;; Lines are strings that keep their own trailing newline, so a region can be
;;; rejoined with string-append and nothing has to track separators. The last
;;; line of a file that does not end in a newline is the one exception, and
;;; normalise-line-endings exists to put that right after a rotation.

(provide
  rotate-region-down
  rotate-region-up
  normalise-line-endings
  ends-with-newline?)

(define (ends-with-newline? s)
  (and (> (string-length s) 0)
    (char=? #\newline (string-ref s (- (string-length s) 1)))))

(define (strip-newline s)
  (if (ends-with-newline? s) (substring s 0 (- (string-length s) 1)) s))

(define (with-newline s)
  (if (ends-with-newline? s) s (string-append s "\n")))

(define (take-first lst n)
  (if (= n 0) '() (cons (car lst) (take-first (cdr lst) (- n 1)))))

(define (list-last lst)
  (if (null? (cdr lst)) (car lst) (list-last (cdr lst))))

;; Region is the moving block followed by the one line below it. Put that
;; trailing line first, so the block ends up one line further down.
(define (rotate-region-down region)
  (cons (list-last region) (take-first region (- (length region) 1))))

;; Region is the one line above followed by the moving block. Put that leading
;; line last.
(define (rotate-region-up region)
  (append (cdr region) (list (car region))))

;; Every line but the final one must end in a newline. The final one ends in a
;; newline only when the region did not run to the end of a file that lacks one.
(define (normalise-line-endings lines trailing-newline?)
  (let loop ([rest lines] [acc '()])
    (cond
      [(null? rest) (reverse acc)]
      [(null? (cdr rest))
        (reverse (cons (if trailing-newline?
                        (with-newline (car rest))
                        (strip-newline (car rest)))
                  acc))]
      [else (loop (cdr rest) (cons (with-newline (car rest)) acc))])))
