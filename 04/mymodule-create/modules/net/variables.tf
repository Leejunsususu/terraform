variable "vpc_cidr" {default = "10.0.0.0/16"}

variable "vpc_tag" {default = {Name = "myVPC"}}

variable "vpc_igw_tag" {default = {Name = "myIGW"}}

variable "vpc_cidr_pubSN" {default = "10.0.1.0/24"}

variable "vpc_pubSN_tag" {default = {Name = "mypubSN"}}

variable "vpc_cidr_RT" {default = "0.0.0.0/0"}

variable "vpc_rt-tag" {default = {Name = "mypubRT"}}