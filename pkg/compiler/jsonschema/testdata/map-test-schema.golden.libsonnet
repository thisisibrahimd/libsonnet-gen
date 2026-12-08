{
  // Helpers to construct a single item of `containers`.
  containers: {
    withImage(image): { image: image },
    withName(name): { name: name },
  },
  // Transforms each element using the function f.
  mapContainers(f): { containers: std.map(f, super.containers) },
  // Transforms the element whose `name` matches using transformFunc.
  mapContainersByName(name, transformFunc): { containers: [if c.name == name then transformFunc(c) else c for c in super.containers] },
  // Transforms each element using the function f.
  mapTags(f): { tags: std.map(f, super.tags) },
  withContainers(containers): { containers: if std.isArray(v=containers) then containers else [containers] },
  // **Note:** This function appends passed data to existing values
  withContainersMixin(containers): { containers+: if std.isArray(v=containers) then containers else [containers] },
  withTags(tags): { tags: if std.isArray(v=tags) then tags else [tags] },
  // **Note:** This function appends passed data to existing values
  withTagsMixin(tags): { tags+: if std.isArray(v=tags) then tags else [tags] },
}
