#!/bin/bash
set -e

# Variables
MANAGER="manager"
WORKERS=("worker1" "worker2" "worker3")
MANAGER_IP="172.28.0.10"

echo "==== 1. Initialisation du Swarm sur le manager ===="
# Vérifier si le manager est déjà dans un swarm
docker exec $MANAGER docker info | grep -q 'Swarm: active' && {
    echo "Le manager est déjà dans un Swarm."
} || {
    docker exec $MANAGER docker swarm init --advertise-addr $MANAGER_IP
    echo "Swarm initialisé sur le manager."
}

# Récupérer le token join pour les workers
WORKER_JOIN_TOKEN=$(docker exec $MANAGER docker swarm join-token -q worker)
echo "Token pour les workers: $WORKER_JOIN_TOKEN"

echo "==== 2. Les workers rejoignent le Swarm ===="
for WORKER in "${WORKERS[@]}"; do
    # Vérifier si le worker est déjà dans un swarm
    docker exec $WORKER docker info | grep -q 'Swarm: active' && {
        echo "$WORKER est déjà dans un Swarm."
    } || {
        docker exec $WORKER docker swarm join --token $WORKER_JOIN_TOKEN $MANAGER_IP:2377
        echo "$WORKER a rejoint le Swarm."
    }
done

echo "==== 3. Vérification ===="
docker exec $MANAGER docker node ls
