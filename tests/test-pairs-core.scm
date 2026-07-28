;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; test-pairs-core.scm - pure pair scanning over a string
;;;
;;; Run from the repo root: steel tests/test-pairs-core.scm

(require "steel-test/test.scm")
(require "../src/pairs-core.scm")

(define quoted "let x = \"bar\";")
;;               0123456789...
;; Opening quote at 8, closing at 12.

(deftest next-pair-finds-a-quote-pair
  (is (equal? '(8 . 12) (next-pair quoted 0 #\" #\")))
  ;; Searching from past the pair finds nothing further on.
  (is (not (next-pair quoted 13 #\" #\"))))

(define nested "a (b (c) d) e")
;;              0123456789...
;; Outer parens at 2 and 10, inner at 5 and 7.

(deftest next-pair-respects-nesting
  (is (equal? '(2 . 10) (next-pair nested 0 #\( #\))))
  (is (equal? '(5 . 7) (next-pair nested 3 #\( #\)))))

(deftest next-pair-returns-false-when-unclosed
  (is (not (next-pair "a (b c" 0 #\( #\))))
  (is (not (next-pair "nothing here" 0 #\[ #\]))))

(deftest prev-pair-scans-backwards
  (is (equal? '(8 . 12) (prev-pair quoted 13 #\" #\")))
  (is (equal? '(2 . 10) (prev-pair nested 12 #\( #\))))
  (is (not (prev-pair nested 1 #\( #\)))))

(deftest closing-for-maps-the-known-pairs
  (is (char=? #\) (closing-for #\()))
  (is (char=? #\] (closing-for #\[)))
  (is (char=? #\} (closing-for #\{)))
  (is (char=? #\> (closing-for #\<)))
  ;; Symmetric characters are their own closer.
  (is (char=? #\" (closing-for #\")))
  (is (char=? #\' (closing-for #\')))
  (is (char=? #\` (closing-for #\`)))
  ;; Anything else is not a pair.
  (is (not (closing-for #\a))))

(run-tests!)
