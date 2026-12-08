{
  traits: {
    // Username
    withUsername(username): { traits+: { username: username } },
  },
  withTraits(traits): { traits: traits },
  // **Note:** This function merges passed data with existing values
  withTraitsMixin(traits): { traits+: traits },
}
