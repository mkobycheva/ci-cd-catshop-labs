#shows network name that edge creates
output "network" {
  description = "The network each environment's proxy joins."
  value = docker_network.edge.name
}