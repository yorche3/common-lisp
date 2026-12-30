(defsystem "distributed_sort"
  :version "0.0.1"
  :author ""
  :license ""
  :depends-on ()
  :components ((:module "src"
                :components
                ((:file "main"))))
  :description ""
  :in-order-to ((test-op (test-op "distributed_sort/tests"))))

(defsystem "distributed_sort/tests"
  :author ""
  :license ""
  :depends-on ("distributed_sort"
               "rove")
  :components ((:module "tests"
                :components
                ((:file "main"))))
  :description "Test system for distributed_sort"
  :perform (test-op (op c) (symbol-call :rove :run c)))
