;; run-tests.lisp
(asdf:load-asd (merge-pathnames "distributed-sort.asd" *load-pathname*))
(asdf:load-system :distributed-sort/tests)
(unless (distributed-sort/tests:run-tests)
  (uiop:quit 1))
