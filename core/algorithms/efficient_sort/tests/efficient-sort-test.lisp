(defpackage efficient-sort/tests
  (:use :cl
        :efficient-sort
        :fiveam)
  (:export #:run-tests))
(in-package :efficient-sort/tests)

(def-suite efficient-sort-suite
  :description "Suite of tests for efficient-sort")
(in-suite efficient-sort-suite)

(defun run-tests ()
  (run! 'efficient-sort-suite))
