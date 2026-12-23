# Inline single-use values

A value used once lives at its use site: inline the expression or call instead of binding it to a variable or wrapper.
- Keep a binding that still does work: a context scope, a cancel path, a name that documents intent.
- When removing code, also remove the bindings it leaves pointless (e.g. a task created only for a race that no longer exists).
- In code reviews, flag single-use bindings as suggestions.
