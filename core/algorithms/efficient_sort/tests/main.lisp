(defpackage efficient_sort/tests/main
  (:use :cl
        :efficient_sort
        :rove))
(in-package :efficient_sort/tests/main)

;; NOTE: To run this test file, execute `(asdf:test-system :efficient_sort)' in your Lisp.

(deftest test-target-1
  (testing "should (= 1 1) to be true"
    (ok (= 1 1))))
