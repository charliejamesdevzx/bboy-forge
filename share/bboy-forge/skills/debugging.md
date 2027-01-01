# Localize a failure

1. Capture exact input, version and exit code with secrets removed.
2. Bisect the flow using one observation at each boundary.
3. Predict a failing case before patching. Keep it as a regression test.
