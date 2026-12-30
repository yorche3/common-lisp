(defsystem "distributed-sort"
  :version "0.0.1"
  :author ""
  :license ""
  :depends-on ()
  :components ((:module "src"
                :components
                ((:file "distributed-sort"))))
  :description ""
  :in-order-to ((test-op (test-op "distributed-sort/tests"))))

(defsystem "distributed-sort/tests"
  :author ""
  :license ""
  :depends-on ("distributed-sort"
               "fiveam")
  :components ((:module "tests"
                :components
                ((:file "distributed-sort-test"))))
  :description "Test system for distributed-sort"
  :perform (test-op (op c) (uiop:symbol-call :distributed-sort/tests :run-tests)))
