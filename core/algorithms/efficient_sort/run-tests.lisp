;; run-tests.lisp
(asdf:load-asd (merge-pathnames "efficient-sort.asd" *load-pathname*))
(asdf:load-system :efficient-sort/tests)
(efficient-sort/tests:run-tests)
