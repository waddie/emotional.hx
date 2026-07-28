;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; test-lines-core.scm - pure line block rotation
;;;
;;; Run from the repo root: steel tests/test-lines-core.scm

(require "steel-test/test.scm")
(require "../src/lines-core.scm")

(deftest rotate-down-moves-trailing-line-to-front
  (is (equal? '("c\n" "a\n" "b\n") (rotate-region-down '("a\n" "b\n" "c\n"))))
  (is (equal? '("b\n" "a\n") (rotate-region-down '("a\n" "b\n")))))

(deftest rotate-up-moves-leading-line-to-back
  (is (equal? '("b\n" "c\n" "a\n") (rotate-region-up '("a\n" "b\n" "c\n"))))
  (is (equal? '("b\n" "a\n") (rotate-region-up '("a\n" "b\n")))))

(deftest newline-detection
  (is (ends-with-newline? "a\n"))
  (is (not (ends-with-newline? "a")))
  (is (not (ends-with-newline? ""))))

(deftest normalise-repairs-a-missing-final-newline
  ;; Region was the end of a file with no trailing newline. After rotation the
  ;; line that is now last must lose its newline, and the one that moved up
  ;; must gain one.
  (is (equal? '("b\n" "a") (normalise-line-endings '("b" "a\n") #false)))
  ;; Region sits mid-file, so every line keeps its newline.
  (is (equal? '("b\n" "a\n") (normalise-line-endings '("b" "a\n") #true)))
  ;; Already correct input is left alone.
  (is (equal? '("b\n" "a") (normalise-line-endings '("b\n" "a") #false))))

(run-tests!)
