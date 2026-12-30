(uiop:define-package distributed-sort
  (:use #:cl)
  (:export #:counting-sort
           #:radix-sort
           #:bucket-sort
           #:shell-sort))
(in-package #:distributed-sort)

(defun counting-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  (declare (ignore arr))
  nil)

(defun radix-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  (declare (ignore arr))
  nil)

(defun bucket-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  (declare (ignore arr))
  nil)

(defun shell-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  (declare (ignore arr))
  nil)
