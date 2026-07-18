"""A dependency-free test rule for the reproduction."""

def _passing_test_impl(ctx):
    executable = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(
        output = executable,
        content = "#!/bin/sh\nexit 0\n",
        is_executable = True,
    )
    return DefaultInfo(executable = executable)

passing_test = rule(
    implementation = _passing_test_impl,
    test = True,
)
