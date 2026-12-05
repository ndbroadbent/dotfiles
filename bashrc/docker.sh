alias dx="docker exec -it"
alias dr="docker run --rm -it"
dxb() { docker exec -it "$1" bash; }
drb() { docker run --rm -it "$1" bash; }
drc() { docker run --rm -it "$1" rails console; }

# References:
# * http://jimhoskins.com/2013/07/27/remove-untagged-docker-images.html
# * https://docs.docker.com/engine/reference/commandline/system_prune/
# * https://forums.docker.com/t/no-space-left-on-device-error/10894/17
# * https://stackoverflow.com/questions/30604846/docker-error-no-space-left-on-device
docker_clean() {
  echo "Removing all untagged Docker images..."
  # shellcheck disable=SC2046 # one argument per ID, on purpose
  docker rmi $(docker images -a | grep "^<none>" | awk '{print $3}')
  echo "Removing all stopped Docker containers..."
  # shellcheck disable=SC2046 # one argument per ID, on purpose
  docker rm $(docker ps -a -q)
  echo "Removing all dangling Docker volumes..."
  # shellcheck disable=SC2046 # one argument per ID, on purpose
  docker volume rm $(docker volume ls -qf dangling=true)
  # echo "Running 'docker system prune -a --volumes -f'"
  # docker system prune -a --volumes -f
}
