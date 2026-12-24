# Bash wrappers for docker run commands


# Removes all images
function docker_rm_all_images() {
	docker rmi $(docker images -q)
}

# Removes all containers
function docker_rm_all_containers() {
	docker rm $(docker ps -a -q)
}

# Stops all containers
function docker_stop_all_containers() {
	docker stop $(docker ps -a -q)
}

# Removes all stopped containers
docker_rm_all_stopped(){
	local name=$1
	local state
	state=$(docker inspect --format "{{.State.Running}}" "$name" 2>/dev/null)

	if [[ "$state" == "false" ]]; then
		docker rm "$name"
	fi
}

# Gets container IP
function docker_ip() {
  docker inspect --format '{{ .NetworkSettings.IPAddress }}' "$@"
}

# Get running containers stats with name
function docker_stats() {
  docker stats --no-stream $(docker inspect -f "{{ .Name }}" $(docker ps -q))
}
