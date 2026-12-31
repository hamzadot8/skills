# Inline single-use values

A value or function used once lives at its use site: inline the expression, call or function body instead of binding it to a variable, wrapper or helper.
- Keep a binding that still does work: a context scope, a cancel path, a name that documents intent, or one that splits an awaited call from what is done with its result.
- Keep a single-use function only when inlining adds nesting or makes the caller much longer.
- When removing code, also remove the bindings it leaves pointless (e.g. a task created only for a race that no longer exists).
- No thin wrappers: a function that only passes its arguments on to one constructor or call is written out at each call site, however often it is used. A helper earns its place by holding logic: a branch, a default worth naming, a check.
- In code reviews, flag single-use bindings and thin wrappers as suggestions.
