{
  // Helpers to construct a single item of `kubeadmConfigPatchesJSON6902`.
  //
  // RFC 6902 JSON patches for kubeadm config.
  kubeadmConfigPatchesJSON6902: {
    withGroup(group): { group: group },
    withKind(kind): { kind: kind },
    withName(name): { name: name },
    withNamespace(namespace): { namespace: namespace },
    withPatch(patch): { patch: patch },
    withVersion(version): { version: version },
  },
  // Transforms each element using the function f.
  mapContainerdConfigPatches(f): { containerdConfigPatches: std.map(f, super.containerdConfigPatches) },
  // Transforms each element using the function f.
  mapContainerdConfigPatchesJSON6902(f): { containerdConfigPatchesJSON6902: std.map(f, super.containerdConfigPatchesJSON6902) },
  // Transforms each element using the function f.
  mapKubeadmConfigPatches(f): { kubeadmConfigPatches: std.map(f, super.kubeadmConfigPatches) },
  // Transforms each element using the function f.
  mapKubeadmConfigPatchesJSON6902(f): { kubeadmConfigPatchesJSON6902: std.map(f, super.kubeadmConfigPatchesJSON6902) },
  // Transforms the element whose `name` matches using transformFunc.
  mapKubeadmConfigPatchesJSON6902ByName(name, transformFunc): { kubeadmConfigPatchesJSON6902: [if c.name == name then transformFunc(c) else c for c in super.kubeadmConfigPatchesJSON6902] },
  // Transforms each element using the function f.
  mapNodes(f): { nodes: std.map(f, super.nodes) },
  networking: {
    // Transforms each element using the function f.
    mapDnsSearch(f): { networking+: { dnsSearch: std.map(f, super.dnsSearch) } },
    withApiServerAddress(apiServerAddress): { networking+: { apiServerAddress: apiServerAddress } },
    withApiServerPort(apiServerPort): { networking+: { apiServerPort: apiServerPort } },
    withDisableDefaultCNI(disableDefaultCNI): { networking+: { disableDefaultCNI: disableDefaultCNI } },
    withDnsSearch(dnsSearch): { networking+: { dnsSearch: if std.isArray(v=dnsSearch) then dnsSearch else [dnsSearch] } },
    // **Note:** This function appends passed data to existing values
    withDnsSearchMixin(dnsSearch): { networking+: { dnsSearch+: if std.isArray(v=dnsSearch) then dnsSearch else [dnsSearch] } },
    // Allowed values: `"ipv4"`, `"ipv6"`, `"dual"`
    withIpFamily(ipFamily): { networking+: { ipFamily: ipFamily } },
    // Allowed values: `"iptables"`, `"ipvs"`, `"nftables"`, `"none"`
    withKubeProxyMode(kubeProxyMode): { networking+: { kubeProxyMode: kubeProxyMode } },
    withPodSubnet(podSubnet): { networking+: { podSubnet: podSubnet } },
    withServiceSubnet(serviceSubnet): { networking+: { serviceSubnet: serviceSubnet } },
  },
  // Helpers to construct a single item of `nodes`.
  //
  // Node definitions. Defaults to a single control-plane node when omitted.
  nodes: {
    // Helpers to construct a single item of `extraMounts`.
    extraMounts: {
      withContainerPath(containerPath): { containerPath: containerPath },
      withHostPath(hostPath): { hostPath: hostPath },
      // Allowed values: `"None"`, `"HostToContainer"`, `"Bidirectional"`
      withPropagation(propagation): { propagation: propagation },
      withReadOnly(readOnly): { readOnly: readOnly },
      withSelinuxRelabel(selinuxRelabel): { selinuxRelabel: selinuxRelabel },
    },
    // Helpers to construct a single item of `extraPortMappings`.
    extraPortMappings: {
      withContainerPort(containerPort): { containerPort: containerPort },
      withHostPort(hostPort): { hostPort: hostPort },
      withListenAddress(listenAddress): { listenAddress: listenAddress },
      // Allowed values: `"TCP"`, `"UDP"`, `"SCTP"`
      withProtocol(protocol): { protocol: protocol },
    },
    // Helpers to construct a single item of `kubeadmConfigPatchesJSON6902`.
    kubeadmConfigPatchesJSON6902: {
      withGroup(group): { group: group },
      withKind(kind): { kind: kind },
      withName(name): { name: name },
      withNamespace(namespace): { namespace: namespace },
      withPatch(patch): { patch: patch },
      withVersion(version): { version: version },
    },
    // Transforms each element using the function f.
    mapExtraMounts(f): { extraMounts: std.map(f, super.extraMounts) },
    // Transforms each element using the function f.
    mapExtraPortMappings(f): { extraPortMappings: std.map(f, super.extraPortMappings) },
    // Transforms each element using the function f.
    mapKubeadmConfigPatches(f): { kubeadmConfigPatches: std.map(f, super.kubeadmConfigPatches) },
    // Transforms each element using the function f.
    mapKubeadmConfigPatchesJSON6902(f): { kubeadmConfigPatchesJSON6902: std.map(f, super.kubeadmConfigPatchesJSON6902) },
    // Transforms the element whose `name` matches using transformFunc.
    mapKubeadmConfigPatchesJSON6902ByName(name, transformFunc): { kubeadmConfigPatchesJSON6902: [if c.name == name then transformFunc(c) else c for c in super.kubeadmConfigPatchesJSON6902] },
    withExtraMounts(extraMounts): { extraMounts: if std.isArray(v=extraMounts) then extraMounts else [extraMounts] },
    // **Note:** This function appends passed data to existing values
    withExtraMountsMixin(extraMounts): { extraMounts+: if std.isArray(v=extraMounts) then extraMounts else [extraMounts] },
    withExtraPortMappings(extraPortMappings): { extraPortMappings: if std.isArray(v=extraPortMappings) then extraPortMappings else [extraPortMappings] },
    // **Note:** This function appends passed data to existing values
    withExtraPortMappingsMixin(extraPortMappings): { extraPortMappings+: if std.isArray(v=extraPortMappings) then extraPortMappings else [extraPortMappings] },
    // Node container image (kindest/node tag).
    withImage(image): { image: image },
    withKubeadmConfigPatches(kubeadmConfigPatches): { kubeadmConfigPatches: if std.isArray(v=kubeadmConfigPatches) then kubeadmConfigPatches else [kubeadmConfigPatches] },
    withKubeadmConfigPatchesJSON6902(kubeadmConfigPatchesJSON6902): { kubeadmConfigPatchesJSON6902: if std.isArray(v=kubeadmConfigPatchesJSON6902) then kubeadmConfigPatchesJSON6902 else [kubeadmConfigPatchesJSON6902] },
    // **Note:** This function appends passed data to existing values
    withKubeadmConfigPatchesJSON6902Mixin(kubeadmConfigPatchesJSON6902): { kubeadmConfigPatchesJSON6902+: if std.isArray(v=kubeadmConfigPatchesJSON6902) then kubeadmConfigPatchesJSON6902 else [kubeadmConfigPatchesJSON6902] },
    // **Note:** This function appends passed data to existing values
    withKubeadmConfigPatchesMixin(kubeadmConfigPatches): { kubeadmConfigPatches+: if std.isArray(v=kubeadmConfigPatches) then kubeadmConfigPatches else [kubeadmConfigPatches] },
    // Labels applied to the node.
    withLabels(labels): { labels: labels },
    // Labels applied to the node.
    //
    // **Note:** This function merges passed data with existing values
    withLabelsMixin(labels): { labels+: labels },
    // Node role in the kind cluster.
    //
    // Allowed values: `"control-plane"`, `"worker"`
    //
    // Default: `"control-plane"`
    withRole(role): { role: role },
  },
  // kind config API version.
  //
  // Allowed values: `"kind.x-k8s.io/v1alpha4"`
  withApiVersion(apiVersion): { apiVersion: apiVersion },
  // TOML merge patches applied to every node containerd config.
  withContainerdConfigPatches(containerdConfigPatches): { containerdConfigPatches: if std.isArray(v=containerdConfigPatches) then containerdConfigPatches else [containerdConfigPatches] },
  // RFC 6902 patches applied to every node containerd config.
  withContainerdConfigPatchesJSON6902(containerdConfigPatchesJSON6902): { containerdConfigPatchesJSON6902: if std.isArray(v=containerdConfigPatchesJSON6902) then containerdConfigPatchesJSON6902 else [containerdConfigPatchesJSON6902] },
  // RFC 6902 patches applied to every node containerd config.
  //
  // **Note:** This function appends passed data to existing values
  withContainerdConfigPatchesJSON6902Mixin(containerdConfigPatchesJSON6902): { containerdConfigPatchesJSON6902+: if std.isArray(v=containerdConfigPatchesJSON6902) then containerdConfigPatchesJSON6902 else [containerdConfigPatchesJSON6902] },
  // TOML merge patches applied to every node containerd config.
  //
  // **Note:** This function appends passed data to existing values
  withContainerdConfigPatchesMixin(containerdConfigPatches): { containerdConfigPatches+: if std.isArray(v=containerdConfigPatches) then containerdConfigPatches else [containerdConfigPatches] },
  // Kubernetes feature gates applied cluster-wide.
  withFeatureGates(featureGates): { featureGates: featureGates },
  // Kubernetes feature gates applied cluster-wide.
  //
  // **Note:** This function merges passed data with existing values
  withFeatureGatesMixin(featureGates): { featureGates+: featureGates },
  // Resource kind. Must be Cluster.
  //
  // Allowed values: `"Cluster"`
  withKind(kind): { kind: kind },
  // RFC 7386 merge patches (inline YAML) applied to kubeadm config.
  withKubeadmConfigPatches(kubeadmConfigPatches): { kubeadmConfigPatches: if std.isArray(v=kubeadmConfigPatches) then kubeadmConfigPatches else [kubeadmConfigPatches] },
  // RFC 6902 JSON patches for kubeadm config.
  withKubeadmConfigPatchesJSON6902(kubeadmConfigPatchesJSON6902): { kubeadmConfigPatchesJSON6902: if std.isArray(v=kubeadmConfigPatchesJSON6902) then kubeadmConfigPatchesJSON6902 else [kubeadmConfigPatchesJSON6902] },
  // RFC 6902 JSON patches for kubeadm config.
  //
  // **Note:** This function appends passed data to existing values
  withKubeadmConfigPatchesJSON6902Mixin(kubeadmConfigPatchesJSON6902): { kubeadmConfigPatchesJSON6902+: if std.isArray(v=kubeadmConfigPatchesJSON6902) then kubeadmConfigPatchesJSON6902 else [kubeadmConfigPatchesJSON6902] },
  // RFC 7386 merge patches (inline YAML) applied to kubeadm config.
  //
  // **Note:** This function appends passed data to existing values
  withKubeadmConfigPatchesMixin(kubeadmConfigPatches): { kubeadmConfigPatches+: if std.isArray(v=kubeadmConfigPatches) then kubeadmConfigPatches else [kubeadmConfigPatches] },
  // Cluster name. Overridden by --name / KIND_CLUSTER_NAME.
  withName(name): { name: name },
  withNetworking(networking): { networking: networking },
  // **Note:** This function merges passed data with existing values
  withNetworkingMixin(networking): { networking+: networking },
  // Node definitions. Defaults to a single control-plane node when omitted.
  withNodes(nodes): { nodes: if std.isArray(v=nodes) then nodes else [nodes] },
  // Node definitions. Defaults to a single control-plane node when omitted.
  //
  // **Note:** This function appends passed data to existing values
  withNodesMixin(nodes): { nodes+: if std.isArray(v=nodes) then nodes else [nodes] },
  // kube-apiserver --runtime-config key/value pairs.
  withRuntimeConfig(runtimeConfig): { runtimeConfig: runtimeConfig },
  // kube-apiserver --runtime-config key/value pairs.
  //
  // **Note:** This function merges passed data with existing values
  withRuntimeConfigMixin(runtimeConfig): { runtimeConfig+: runtimeConfig },
}
