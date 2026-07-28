;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; test-columns-core.scm - pure column arithmetic
;;;
;;; Run from the repo root: steel tests/test-columns-core.scm

(require "steel-test/test.scm")
(require "../src/columns-core.scm")

;; Line "beta\n" occupying offsets 6..10, newline at 10.
(deftest same-line-step-moves-within-the-line
  (is (= 8 (same-line-step 7 6 10 1)))
  (is (= 6 (same-line-step 7 6 10 -1))))

(deftest same-line-step-refuses-to-leave-the-line
  ;; At the newline, moving right would land on the next line.
  (is (= 10 (same-line-step 10 6 10 1)))
  ;; At the first column, moving left would land on the line above.
  (is (= 6 (same-line-step 6 6 10 -1))))

(deftest same-line-step-handles-an-empty-line
  ;; Line contains only its newline: start and last are the same offset.
  (is (= 6 (same-line-step 6 6 6 1)))
  (is (= 6 (same-line-step 6 6 6 -1))))

;; Helix ranges are half-open. A cursor resting on char 0 is (anchor 0, head 1),
;; so the head is one PAST the character the cursor is on. Reading the head as
;; the cursor position makes every motion travel two characters and skip the
;; clamp entirely, which is what these three guard against.
(deftest cursor-of-recovers-the-char-under-a-forward-cursor
  (is (= 0 (cursor-of 0 1)))
  (is (= 4 (cursor-of 0 5)))
  ;; A backward selection has its head at or before the anchor; the head is
  ;; then the cursor position itself.
  (is (= 2 (cursor-of 5 2)))
  ;; A genuinely empty range has nothing to step back from.
  (is (= 3 (cursor-of 3 3))))

(deftest head-for-builds-a-one-char-cursor
  (is (= 1 (head-for 0)))
  (is (= 6 (head-for 5))))

(deftest extend-head-keeps-the-anchor-covered
  ;; Extending forwards from anchor 2 onto char 5 must cover char 5.
  (is (= 6 (extend-head 2 5)))
  ;; Extending backwards from anchor 5 onto char 2 stops at 2.
  (is (= 2 (extend-head 5 2)))
  ;; Landing on the anchor itself still covers one character.
  (is (= 3 (extend-head 2 2))))

;; Target line "gamma\n" occupying offsets 11..16, newline at 16.
(deftest anchored-column-keeps-a-newline-cursor-on-newlines
  (is (= 16 (anchored-column 11 16 3 #true #false))))

(deftest anchored-column-avoids-landing-on-a-newline
  ;; Goal column 3 is an ordinary char, so it is taken as-is.
  (is (= 14 (anchored-column 11 16 3 #false #false)))
  ;; Goal column 5 is the newline, so step one left.
  (is (= 15 (anchored-column 11 16 5 #false #false)))
  ;; Goal column past the end of the line gets the same treatment.
  (is (= 15 (anchored-column 11 16 40 #false #false))))

(deftest anchored-column-lands-on-an-empty-line
  ;; Empty line: start and last are the same offset, and the cursor goes there
  ;; whatever it was doing before.
  (is (= 11 (anchored-column 11 11 3 #false #true)))
  (is (= 11 (anchored-column 11 11 3 #true #true))))

(deftest anchored-column-handles-a-one-char-line
  ;; Line "x\n": start 11, newline 12. Column 0 is fine.
  (is (= 11 (anchored-column 11 12 0 #false #false)))
  ;; Column 1 is the newline, so step left to 11 rather than before the line.
  (is (= 11 (anchored-column 11 12 1 #false #false))))

;; An empty line has exactly one position, so sitting on it says nothing about
;; whether the cursor was following newlines or avoiding them. Re-deriving the
;; answer from position alone makes newline-following sticky the moment the
;; cursor crosses a blank line, which #10576 explicitly rules out.
(deftest following-newlines-reads-position-on-a-normal-line
  ;; Line "gamma\n": start 11, newline 16. On the newline means following.
  (is (following-newlines? 11 16 16 #false))
  ;; On an ordinary char means avoiding, even if we were following before.
  (is (not (following-newlines? 11 16 14 #true))))

(deftest following-newlines-carries-state-across-an-empty-line
  ;; Empty line: start and last are both 11. The previous answer stands.
  (is (not (following-newlines? 11 11 11 #false)))
  (is (following-newlines? 11 11 11 #true)))

;; A goal column has to survive consecutive vertical moves, or crossing a blank
;; line resets it to 0. It must NOT survive anything else, so it is only
;; trusted when the cursor is exactly where the last vertical move left it.
(deftest vertical-state-is-trusted-only-where-it-left-the-cursor
  (is (vertical-state-valid? '(24 12 #false) 24))
  (is (not (vertical-state-valid? '(24 12 #false) 30)))
  ;; No history at all.
  (is (not (vertical-state-valid? #false 24))))

(deftest goal-column-survives-a-consecutive-move
  ;; Cursor sits on an empty line at 24, but the last move recorded column 12.
  (is (= 12 (goal-column-for 24 24 '(24 12 #false))))
  ;; The user moved elsewhere, so the remembered column is stale.
  (is (= 3 (goal-column-for 14 11 '(24 12 #false))))
  ;; Nothing remembered: derive it from where the cursor is.
  (is (= 3 (goal-column-for 14 11 #false))))

(run-tests!)
