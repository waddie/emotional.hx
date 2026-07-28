;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; pairs.scm - select inside or around the next or previous character pair.
;;;
;;; Implements helix-editor/helix#11695. Each command waits for one keypress
;;; naming the pair character, then searches from the cursor and selects.

(require-builtin helix/core/text as text.)
(require-builtin helix/components as helix.components.)
(require "emotional.hx/src/doc.scm")
(require "emotional.hx/src/pairs-core.scm")
(require "helix/static.scm") ; range, range->from
(require "helix/misc.scm") ; set-status!, on-key-callback

(provide
  match_inside_next
  match_around_next
  match_inside_prev
  match_around_prev)

;;@doc
;; Select the contents of the next character pair. Prompts for the pair
;; character.
(define (match_inside_next)
  (await-pair-char #true #false))

;;@doc
;; Select the next character pair including its delimiters. Prompts for the
;; pair character.
(define (match_around_next)
  (await-pair-char #true #true))

;;@doc
;; Select the contents of the previous character pair. Prompts for the pair
;; character.
(define (match_inside_prev)
  (await-pair-char #false #false))

;;@doc
;; Select the previous character pair including its delimiters. Prompts for the
;; pair character.
(define (match_around_prev)
  (await-pair-char #false #true))

(define (await-pair-char forward? around?)
  (set-status! "emotional: pair character?")
  (on-key-callback
    (lambda (event)
      (let ([ch (helix.components.on-key-event-char event)])
        (if (not ch)
          (set-status! "emotional: not a pair character")
          (match-pair ch forward? around?))))))

(define (match-pair ch forward? around?)
  (let ([close (closing-for ch)])
    (if (not close)
      (set-status! "emotional: not a pair character")
      (let* ([rope (current-rope)]
             [text (text.rope->string rope)]
             [pos (range->from (primary-range))]
             [found (if forward?
                     (next-pair text pos ch close)
                     (prev-pair text pos ch close))])
        (if (not found)
          (set-status! (if forward?
                        "emotional: no pair ahead"
                        "emotional: no pair behind"))
          ;; Inside spans the chars between the delimiters; around includes
          ;; them. Heads are exclusive, so the closer gets a +1 either way.
          (set-range! (if around?
                       (range (car found) (+ (cdr found) 1))
                       (range (+ (car found) 1) (cdr found)))))))))
