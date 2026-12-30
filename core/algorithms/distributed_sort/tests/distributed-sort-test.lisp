(defpackage distributed-sort/tests
  (:use :cl
        :distributed-sort
        :fiveam)
  (:export #:run-tests))
(in-package :distributed-sort/tests)

(def-suite distributed-sort-suite
  :description "Suite of tests for distributed sorting")
(in-suite distributed-sort-suite)

(defun run-tests ()
  (run! 'distributed-sort-suite))
