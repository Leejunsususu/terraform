variable "names" {
  default = ["neo", "trinity", "morpheus"]
}

output "upper_names" {
  value = [for name in var.names: upper(name) if length(name) < 5]
}

variable "hero_thousand_faces" {
  description = "map"
  type        = map(string)
  default     = {
    neo      = "hero"
    trinity  = "love interest"
    morpheus = "mentor"
  }
}

output "bios" {
  value = [for name, role in var.hero_thousand_faces : "${name}, ${role}"]
}