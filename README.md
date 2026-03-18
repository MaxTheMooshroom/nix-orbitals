
# NixOS Orbitals

***NOTE:*** This is still in the design phase. Nothing here is
functional __yet__.

This is a model for deploying NixOS configurations to network(s) of
devices that have very specific and restricted configurations for
interactions between one another.

Deploying an orbital configuration will generate a NixOS configuration
for each node, as well as generating synmmetric modules for each
relationship between nodes.

Orbital types exist on different network layers, and exist on a
hierarchy:
- Lagrange-points
- Stations
- Satellites
- Vessels

A planet-wide flake is created, which requires an input flake for
each node in the local planetary network. These inputs to the
planet-level flake are used to generate outputs that validate and
verify those flake inputs when consumed by their node for generating
the NixOS image for itself.

Basically, each node's is a flake input to the flake for the planet
itself. Then, when each of that planet's nodes consume their own flake
for generating a NixOS build, they take the planet's flake as a
function parameter. This is because the planet's flake generates a
symmetric result for each of its nodes that can be used for
validation, as well as providing each other keys so that the nodes
within a planet can securely access one another without concern.

A planet's Lagrange-points exist to define how that planet's network
can interact with external networks, as well as how external networks
can interact with it. Generally this will be more blanket policies,
since it's not practical to define a configuration between a local
network and all other networks.


## Planet

The planet-level flake must have each its nodes as an input to the flake
itself.

```nix
{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs-lib.follows = "flake-parts/nixpkgs-lib";
    nix-orbitals.url = "github:MaxTheMooshroom/nix-orbitals";

    my-node.url = "github:MyUser/MyNode";
  };

  outputs = { nixpkgs-lib, flake-parts, nix-orbitals, ... }@inputs:
    with builtins; let inherit (nixpkgs-lib) lib; in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = lib.systems.flakeExposed;

      imports = [ nix-orbitals.flakeModules.planet ];

      orbitals.planets.my-planet = {
        host = "my-node";

        nodes = nix-orbitals.lib.mkNodes inputs [ "my-node" ];
      };
    };
}
```

And then on the host device run:

`nixos-rebuild switch --flake github:MyUser/MyOrbitals#my-node`

or, from any device with permissions to switch nixos on the host as a
remote device, run:

```
nixos-rebuild switch --flake github:MyUser/MyOrbitals#my-node   \
    --fast                                                      \
    --target-host my-node-hostname                              \
    --build-host my-node-hostname
```


## Lagrange Points

Lagrange-points are fixed-location (relative to the planetary body),
fixed-function services for the home network.

Each of these exports one or more nixos- and/or flake-modules for
configuring local systems' services to use the lagrange point for
its available services.


### L1

Fixed-function egress-point for local-origin, foreign-destination traffic.
This is only applicable to traffic from the intra-system node for which
an explicit configuration exists. If the origin intra-system node and the
local body do not both have explicit configurations for this traffic,
this traffic will instead fall back to L4.

This will typically be used to export one or more modules to be used in the
configuration of an OpenWRT image built by Nix. This OpenWRT image is then
deployed to a router/modem for the local network. L1 and L2 configurations
are fully compatible with each other, as they do not overlap in purpose
and/or function.


### L2

Fixed-function ingress-point for foreign-origin, local-destination traffic.
This is used to determine what outgoing traffic is allowed, for nodes
belonging to the local planetary network. For example, whether or not to
block access to potentially-insecure locations such as NPM's package index.

This will typically be used to export one or more modules to be used in the
configuration of an OpenWRT image built by Nix. This OpenWRT image is then
deployed to a router/modem for the local network. L1 and L2 configurations
are fully compatible with each other, as they do not overlap in purpose
and/or function.


### L3

A relay for occluded end-points which holds a data cache for optimized
traffic.

Practically speaking, this will either be for connections in other
countries that have particularly large latencies, or for high-expense
requests, such as API calls with low request-limits and/or API calls with
high per-request financial costs.

To reduce the need for traffic between L3 and L4/L5, L3's deployment should,
where possible and appropriate, utilize a cache of data for
frequently-accessed data.

#### Optimizing

- for request-limits (low request-count and/or high per-request cost):
    * Local-origin requests that have a cache-miss at L3 should be as
    non-specific as possible when requesting data from the endpoint, and
    applying filters to the returned data only at the L3 point. This
    reduces the traffic to the end-point.


### L4

L4 Lagrange-points are ingress-configurations deployed to remote systems
(usually a VPS of some sort) and are reverse-proxies for services on a
local L2 configuration.


### L5

TBD

<!--
    TBD: deployed to a remote system for managing out-going traffic.
    This could be an external filter, or a remote proxy for local
    traffic. Is there a practical use-case for L5 Lagrange-points?
    Remains unclear atp.
-->

## Satellites

Satellites are local machines that provide a service, such as
[HAOS](https://github.com/home-assistant/operating-system),
DNS-level ad-blocking services like PiHole, local bitlocker
instances for shared login access, etc.


## Stations

Stations are local machines that can be safely assumed as permanent
fixtures of the planetary network. Desktops running specific services
would be examples of Stations. They are local, "grounded"
service-providers.


## Vessels

While stations are permanent fixtures, vessels are not. At least,
they cannot be assumed as such. They may appear or disappear at any
moment, along with any services they provide. Vessel-hosted services
are highly discouraged except for short-term needs. These would be
like phones/tablets/laptops within the planetary network.

