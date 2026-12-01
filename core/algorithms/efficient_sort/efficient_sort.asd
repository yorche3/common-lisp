(defsystem "efficient_sort"
  :version "0.0.1"
  :author ""
  :license ""
  :depends-on ()
  :components ((:module "src"
                :components
                ((:file "main"))))
  :description ""
  :in-order-to ((test-op (test-op "efficient_sort/tests"))))

(defsystem "efficient_sort/tests"
  :author ""
  :license ""
  :depends-on ("efficient_sort"
               "rove")
  :components ((:module "tests"
                :components
                ((:file "main"))))
  :description "Test system for efficient_sort"
  :perform (test-op (op c) (symbol-call :rove :run c)))
