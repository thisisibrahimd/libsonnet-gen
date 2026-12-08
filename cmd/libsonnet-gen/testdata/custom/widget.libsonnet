{
  example+: { v1+: { widget+: {
    small(name):: self.new(name) + self.spec.withSize(1),
  } } },
}
