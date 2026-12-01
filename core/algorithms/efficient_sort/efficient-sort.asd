(defsystem "efficient-sort"
  :version "0.0.1"
  :author ""
  :license ""
  :depends-on ()
  :components ((:module "src"
                :components
                ((:file "efficient-sort"))))
  :description "Efficient sorting algorithms (heap sort, red-black tree) in Common Lisp"
  :in-order-to ((test-op (test-op "efficient-sort/tests"))))

(defsystem "efficient-sort/tests"
  :author ""
  :license ""
  :description "Test system for efficient-sort"
  :depends-on ("efficient-sort"
               "fiveam")
  :components ((:module "tests"
                :components
                ((:file "efficient-sort-test"))))
  :perform (test-op (op c) (uiop:symbol-call :efficient-sort/tests :run-tests)))
