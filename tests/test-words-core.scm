;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; test-words-core.scm - merging the ranges a repeated motion passes through
;;;
;;; Run from the repo root: steel tests/test-words-core.scm

(require "steel-test/test.scm")
(require "../src/words-core.scm")

(deftest sweep-spans-first-anchor-to-last-head
  ;; Three hops: anchor of the first, head of the last.
  (is (equal? '(0 . 20) (sweep '((0 . 6) (6 . 12) (17 . 20)) '(0 . 0)))))

(deftest sweep-of-a-single-step-is-that-step
  (is (equal? '(0 . 6) (sweep '((0 . 6)) '(0 . 0)))))

(deftest sweep-with-no-steps-returns-the-fallback
  ;; The motion could not move at all, e.g. at the end of the buffer.
  (is (equal? '(9 . 9) (sweep '() '(9 . 9)))))

(deftest sweep-handles-a-backwards-motion
  ;; Moving back by words: the first hop's anchor is the rightmost point.
  (is (equal? '(20 . 0) (sweep '((20 . 17) (17 . 12) (6 . 0)) '(20 . 20)))))

(run-tests!)
