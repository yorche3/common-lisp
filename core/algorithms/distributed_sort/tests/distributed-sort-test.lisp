(defpackage distributed-sort/tests
  (:use :cl
        :distributed-sort
        :fiveam)
  (:export #:run-tests))
(in-package :distributed-sort/tests)

(def-suite distributed-sort-suite
  :description "Suite of tests for distributed sorting")
(in-suite distributed-sort-suite)

;; Inputs and outputs are plain vectors; absent input is NIL, distinct from #().
(defparameter counting-sort-input #(4 2 2 8 3 3 1))
(defparameter counting-sort-output #(1 2 2 3 3 4 8))
(defparameter radix-sort-input #(170 45 75 90 802 24 2 66))
(defparameter radix-sort-output #(2 24 45 66 75 90 170 802))
(defparameter shell-sort-input #(12 34 54 2 3))
(defparameter shell-sort-output #(2 3 12 34 54))
(defparameter counting-sort-zeros-input #(0 0 1 0))
(defparameter counting-sort-zeros-output #(0 0 0 1))
(defparameter bucket-sort-input #(8 2 4 1))
(defparameter bucket-sort-output #(1 2 4 8))
(defparameter bucket-sort-equal-input #(5 5 5 5))
(defparameter bucket-sort-equal-output #(5 5 5 5))
(defparameter bucket-sort-outlier-input #(2 1 0 16))
(defparameter bucket-sort-outlier-output #(0 1 2 16))
(defparameter duplicates-large-input #(1000 0 10 1000))
(defparameter duplicates-large-output #(0 10 1000 1000))
(defparameter radix-sort-digits-input #(21 12 11))
(defparameter radix-sort-digits-output #(11 12 21))
(defparameter radix-sort-zeros-input #(0 0))
(defparameter radix-sort-zeros-output #(0 0))
(defparameter shell-sort-interleaved-input #(4 0 5 1 6 2 7 3))
(defparameter shell-sort-interleaved-output #(0 1 2 3 4 5 6 7))
(defparameter empty-input #())
(defparameter empty-output #())
(defparameter single-input #(5))
(defparameter single-output #(5))
(defparameter common-input #(3 0 3 1))
(defparameter common-output #(0 1 3 3))

(defstruct test-case
  name
  operation
  input
  expected-output)

(defun run-cases (cases)
  (dolist (case cases)
    ;; Sorts may work in place, so each case receives a fresh copy.
    (let ((actual-output (funcall (test-case-operation case)
                                  (copy-seq (test-case-input case)))))
      (is (equalp actual-output (test-case-expected-output case))
          "~A should return ~S, but returned ~S"
          (test-case-name case)
          (test-case-expected-output case)
          actual-output))))

(defun make-cases (operations name input expected-output)
  (loop for (label . operation) in operations
        collect (make-test-case :name (format nil "~A ~A ~S" label name input)
                                :operation operation
                                :input input
                                :expected-output expected-output)))

(defparameter all-operations
  (list (cons "counting-sort" #'counting-sort)
        (cons "radix-sort" #'radix-sort)
        (cons "bucket-sort" #'bucket-sort)
        (cons "shell-sort" #'shell-sort)))

(defun case-for (label operation name input expected-output)
  (make-test-case :name (format nil "~A ~A ~S" label name input)
                  :operation operation
                  :input input
                  :expected-output expected-output))

(test counting-sort
  (run-cases
   (list (case-for "counting-sort" #'counting-sort "sorts duplicates"
                   counting-sort-input counting-sort-output)
         (case-for "counting-sort" #'counting-sort "sorts zeros"
                   counting-sort-zeros-input counting-sort-zeros-output))))

(test radix-sort
  (run-cases
   (list (case-for "radix-sort" #'radix-sort "sorts mixed digit counts"
                   radix-sort-input radix-sort-output)
         (case-for "radix-sort" #'radix-sort "sorts by each digit"
                   radix-sort-digits-input radix-sort-digits-output)
         (case-for "radix-sort" #'radix-sort "keeps zeros"
                   radix-sort-zeros-input radix-sort-zeros-output))))

(test bucket-sort
  (run-cases
   (list (case-for "bucket-sort" #'bucket-sort "sorts values"
                   bucket-sort-input bucket-sort-output)
         (case-for "bucket-sort" #'bucket-sort "keeps equal values"
                   bucket-sort-equal-input bucket-sort-equal-output)
         (case-for "bucket-sort" #'bucket-sort "sorts with an outlier"
                   bucket-sort-outlier-input bucket-sort-outlier-output))))

(test shell-sort
  (run-cases
   (list (case-for "shell-sort" #'shell-sort "sorts values"
                   shell-sort-input shell-sort-output)
         (case-for "shell-sort" #'shell-sort "sorts interleaved values"
                   shell-sort-interleaved-input shell-sort-interleaved-output))))

(test bucket-and-radix-sort-duplicates
  (run-cases
   (make-cases (list (assoc "bucket-sort" all-operations :test #'string=)
                     (assoc "radix-sort" all-operations :test #'string=))
               "sorts duplicates with large values"
               duplicates-large-input duplicates-large-output)))

(test all-sorts-empty-and-single
  (run-cases (append (make-cases all-operations "returns empty"
                                 empty-input empty-output)
                     (make-cases all-operations "returns single element"
                                 single-input single-output))))

(test all-sorts-common-input
  (run-cases (make-cases all-operations "sorts common input"
                         common-input common-output)))

(test all-sorts-absent-input
  (dolist (entry all-operations)
    (let ((actual-output (funcall (cdr entry) nil)))
      (is (null actual-output)
          "~A should return NIL for absent input, but returned ~S"
          (car entry)
          actual-output)
      (is (not (equalp actual-output empty-output))
          "~A should distinguish absent input from the empty vector"
          (car entry)))))

(defun run-tests ()
  (run! 'distributed-sort-suite))
