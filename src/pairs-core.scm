;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; pairs-core.scm - find the pair of characters nearest the cursor.
;;;
;;; Bracket pairs nest, so scanning carries a depth counter. Quote-like pairs
;;; use the same character at both ends and cannot nest, so the match is simply
;;; the next occurrence. Offsets are char indices into `text`.

(provide
  next-pair
  prev-pair
  closing-for)

(define (closing-for ch)
  (cond
    [(char=? ch #\() #\)]
    [(char=? ch #\[) #\]]
    [(char=? ch #\{) #\}]
    [(char=? ch #\<) #\>]
    [(char=? ch #\") #\"]
    [(char=? ch #\') #\']
    [(char=? ch #\`) #\`]
    [else #false]))

(define (index-of text ch start)
  (let loop ([i start])
    (cond
      [(>= i (string-length text)) #false]
      [(char=? ch (string-ref text i)) i]
      [else (loop (+ i 1))])))

(define (last-index-of text ch start)
  (let loop ([i start])
    (cond
      [(< i 0) #false]
      [(char=? ch (string-ref text i)) i]
      [else (loop (- i 1))])))

;; From an opening char at `open-idx`, find its partner to the right.
(define (match-forward text open-idx open close)
  (if (char=? open close)
    (index-of text close (+ open-idx 1))
    (let loop ([i (+ open-idx 1)] [depth 1])
      (cond
        [(>= i (string-length text)) #false]
        [(char=? (string-ref text i) open) (loop (+ i 1) (+ depth 1))]
        [(char=? (string-ref text i) close)
          (if (= depth 1) i (loop (+ i 1) (- depth 1)))]
        [else (loop (+ i 1) depth)]))))

;; From a closing char at `close-idx`, find its partner to the left.
(define (match-backward text close-idx open close)
  (if (char=? open close)
    (last-index-of text open (- close-idx 1))
    (let loop ([i (- close-idx 1)] [depth 1])
      (cond
        [(< i 0) #false]
        [(char=? (string-ref text i) close) (loop (- i 1) (+ depth 1))]
        [(char=? (string-ref text i) open)
          (if (= depth 1) i (loop (- i 1) (- depth 1)))]
        [else (loop (- i 1) depth)]))))

;; The first complete pair opening at or after `pos`.
(define (next-pair text pos open close)
  (let ([o (index-of text open pos)])
    (if (not o)
      #false
      (let ([c (match-forward text o open close)])
        (if (not c) #false (cons o c))))))

;; The first complete pair closing at or before `pos`.
(define (prev-pair text pos open close)
  (let ([c (last-index-of text close pos)])
    (if (not c)
      #false
      (let ([o (match-backward text c open close)])
        (if (not o) #false (cons o c))))))
