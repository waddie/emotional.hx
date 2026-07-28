;; Copyright (C) 2026 Tom Waddington
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU Affero General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;;; doc.scm - the thin layer between Helix and this plug-in's pure logic.
;;;
;;; Nothing here decides anything. It reads the focused document and the
;;; primary selection, converts between char offsets and line indices, and
;;; writes a selection back. Feature logic belongs in the *-core modules,
;;; which stay loadable under the bare steel CLI so they can be tested.

(require-builtin helix/core/text as text.)
(require "helix/editor.scm") ; editor-focus, editor->doc-id, editor->text
(require "helix/static.scm") ; selection and range accessors

(provide
  current-rope
  primary-range
  set-range!
  char->line
  line->char
  line-end-char
  line-text
  last-line-index)

(define (current-rope)
  (editor->text (editor->doc-id (editor-focus))))

(define (primary-range)
  (selection->primary-range (current-selection-object)))

(define (set-range! r)
  (set-current-selection-object! (range->selection r)))

(define (char->line rope c)
  (text.rope-char->line rope c))

(define (line->char rope l)
  (text.rope-line->char rope l))

;; ropey reports a trailing empty line when the text ends in a newline, so the
;; last line a cursor can actually sit on is one back from the count in that
;; case. Every bounds check in this plug-in goes through here.
(define (last-line-index rope)
  (let ([n (text.rope-len-lines rope)])
    (if (and (> n 1)
         (= (line->char rope (- n 1)) (text.rope-len-chars rope)))
      (- n 2)
      (- n 1))))

;; One past the last char of the line, which is the start of the next line
;; where there is one, and the end of the document otherwise.
(define (line-end-char rope l)
  (if (< (+ l 1) (text.rope-len-lines rope))
    (line->char rope (+ l 1))
    (text.rope-len-chars rope)))

(define (line-text rope l)
  (text.rope->string (text.rope->slice rope
                      (line->char rope l)
                      (line-end-char rope l))))
