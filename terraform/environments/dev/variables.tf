variable "aws_region" {
  description = "Region AWS utilizada para el despliegue."
  type        = string
  default     = "us-east-2"
}

variable "s3_bucket_name" {
  description = "Nombre del bucket de almacenamiento del inventario"
  type        = string
}

variable "app_secret_key" {
  description = "Clave de seguridad de Flask"
  type        = string
  sensitive   = true
}

variable "app_image_tag" {
  description = "Etiqueta de la imagen Docker"
  type        = string
  default     = "latest"
}

variable "app_desired_capacity" {
  description = "Cantidad inicial de instancias EC2"
  type        = number
  default     = 0
}

variable "demo_cidr" {
  description = "Direccion IP autorizada para acceder a la aplicacion"
  type        = string
}