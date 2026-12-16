#!/bin/bash
# Muestra los nodos del cluster: id, direccion, localidad, disponible y vivo
cockroach node status --insecure --host=localhost:${1:-26257} --format=tsv | cut -f1,2,7,9,10 | column -t -s $'\t'
