# 1 processus : detectCores() rend 1
un <- function(...) 1L; environment(un) <- baseenv(); ns <- asNamespace("parallel"); unlockBinding("detectCores", ns); assign("detectCores", un, ns); pe <- as.environment("package:parallel")
