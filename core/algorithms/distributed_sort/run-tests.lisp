;; run-tests.lisp
(asdf:load-asd (merge-pathnames "distributed-sort.asd" *load-pathname*))
(asdf:load-system :distributed-sort/tests)
(distributed-sort/tests:run-tests)
