"""A minimal module extension used to require isolated extension usages."""

def _repository_impl(repository_ctx):
    repository_ctx.file("BUILD.bazel", "")

_generated_repository = repository_rule(implementation = _repository_impl)

def _repro_impl(module_ctx):
    _generated_repository(name = "generated")

repro = module_extension(implementation = _repro_impl)
