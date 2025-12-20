# Rook/Ceph Persistent Storage

This directory contains the necessary configuration to deploy Rook/Ceph as a persistent storage solution for your Talos Linux Kubernetes cluster using Flux CD.

## Overview

Rook is an open source cloud-native storage orchestrator that turns storage software (like Ceph) into self-managing, self-scaling, and self-healing storage services. Ceph is a highly scalable distributed storage solution that provides block, file, and object storage.

## Prerequisites

1. A Talos Linux Kubernetes cluster with at least 3 worker nodes
2. Each worker node should have at least one additional disk for Ceph to use (beyond the OS disk)
3. Flux CD installed and configured on the cluster

## Configuration Overview

The deployment consists of:

1. **Rook Operator**: Manages the Ceph cluster
2. **Ceph Cluster**: The actual storage cluster
3. **Storage Classes**: Predefined storage classes for different use cases

## Storage Classes

Three storage classes are provided:

1. **ceph-block** (default): Standard block storage for most applications
2. **ceph-filesystem**: Shared filesystem storage when multiple pods need to access the same files
3. **ceph-block-high-perf**: High-performance block storage for I/O intensive workloads

## Usage

### Using Block Storage (RBD)

To create a PersistentVolumeClaim (PVC) using the default block storage:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: my-rbd-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: ceph-block
```

### Using Shared Filesystem (CephFS)

To create a PVC that can be mounted by multiple pods simultaneously:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: my-cephfs-pvc
spec:
  accessModes:
    - ReadWriteMany
  resources:
    requests:
      storage: 1Gi
  storageClassName: ceph-filesystem
```

### Using High-Performance Block Storage

For applications requiring higher I/O performance:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: my-high-perf-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: ceph-block-high-perf
```

## Accessing the Ceph Dashboard

The Ceph dashboard provides monitoring and management capabilities for your Ceph cluster. It's configured to be available at: https://ceph.example.com (you should change this to your own domain in the cluster-release.yaml file)

Default login credentials for the dashboard (you should change these after first login):
- Username: admin
- Password: The password is stored in a Kubernetes secret, and can be retrieved with:
  ```
  kubectl -n rook-ceph get secret rook-ceph-dashboard-password -o jsonpath="{['data']['password']}" | base64 --decode
  ```

## Maintenance

### Checking Cluster Status

```bash
kubectl -n rook-ceph get cephclusters
```

### Scaling Storage

You can scale your storage by adding more disks to existing nodes or by adding new nodes with disks. Update the `cluster-release.yaml` file with the new configuration.

### Upgrading Rook/Ceph

Upgrades should be handled carefully. Always:
1. Check the Rook upgrade guide for the specific version
2. Backup any critical data
3. Update the Helm chart version in the operator-release.yaml and cluster-release.yaml files
4. Let Flux apply the changes

## Troubleshooting

If you encounter issues:

1. Check the Rook Operator logs:
   ```
   kubectl -n rook-ceph logs -l app=rook-ceph-operator
   ```

2. Check the Ceph status using the Rook toolbox:
   ```
   kubectl -n rook-ceph exec -it $(kubectl -n rook-ceph get pod -l "app=rook-ceph-tools" -o jsonpath='{.items[0].metadata.name}') -- ceph status
   ```

3. Consult the [Rook troubleshooting documentation](https://rook.io/docs/rook/latest/Troubleshooting/ceph-common-issues/)

4. Remember that Talos Linux is immutable, so configuration must be done through the proper APIs rather than direct node access.

## Important Notes for Talos Linux

- Talos Linux reserves an entire disk for the OS installation
- During Talos upgrades, follow the recommendations in the [Ceph with Rook guide for Talos](https://www.talos.dev/v1.5/kubernetes-guides/configuration/ceph-with-rook/) to ensure cluster health
- Always perform maintenance on one node at a time to maintain quorum