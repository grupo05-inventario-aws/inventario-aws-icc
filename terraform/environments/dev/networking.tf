# Internet Gateway de la VPC.
resource "aws_internet_gateway" "inventario" {
  vpc_id = aws_vpc.inventario.id

  tags = {
    Name = "inventario-igw-dev"
  }
}

# Subredes privadas de computo.
resource "aws_subnet" "compute_a" {
  vpc_id            = aws_vpc.inventario.id
  cidr_block        = "10.0.10.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "inventario-compute-a-dev"
    Tier = "private"
  }
}

resource "aws_subnet" "compute_b" {
  vpc_id            = aws_vpc.inventario.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "us-east-2b"

  tags = {
    Name = "inventario-compute-b-dev"
    Tier = "private"
  }
}

# Subredes privadas de aplicaciones.
resource "aws_subnet" "app_a" {
  vpc_id            = aws_vpc.inventario.id
  cidr_block        = "10.0.20.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "inventario-app-a-dev"
    Tier = "private"
  }
}

resource "aws_subnet" "app_b" {
  vpc_id            = aws_vpc.inventario.id
  cidr_block        = "10.0.21.0/24"
  availability_zone = "us-east-2b"

  tags = {
    Name = "inventario-app-b-dev"
    Tier = "private"
  }
}

# Subredes privadas de datos.
resource "aws_subnet" "data_a" {
  vpc_id            = aws_vpc.inventario.id
  cidr_block        = "10.0.30.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "inventario-data-a-dev"
    Tier = "private"
  }
}

resource "aws_subnet" "data_b" {
  vpc_id            = aws_vpc.inventario.id
  cidr_block        = "10.0.31.0/24"
  availability_zone = "us-east-2b"

  tags = {
    Name = "inventario-data-b-dev"
    Tier = "private"
  }
}

# Direcciones IP para los NAT Gateway.
resource "aws_eip" "nat_a" {
  domain = "vpc"

  tags = {
    Name = "inventario-eip-a-dev"
  }
}

resource "aws_eip" "nat_b" {
  domain = "vpc"

  tags = {
    Name = "inventario-eip-b-dev"
  }
}

# NAT Gateway de la zona A.
resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = aws_subnet.public_a.id

  depends_on = [aws_internet_gateway.inventario]

  tags = {
    Name = "inventario-nat-a-dev"
  }
}

# NAT Gateway de la zona B.
resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.nat_b.id
  subnet_id     = aws_subnet.public_b.id

  depends_on = [aws_internet_gateway.inventario]

  tags = {
    Name = "inventario-nat-b-dev"
  }
}

# Tabla de rutas publicas.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.inventario.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.inventario.id
  }

  tags = {
    Name = "inventario-rt-public-dev"
  }
}

# Asociaciones de las subredes publicas.
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# Tabla de rutas privadas de la zona A.
resource "aws_route_table" "private_a" {
  vpc_id = aws_vpc.inventario.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_a.id
  }

  tags = {
    Name = "inventario-rt-private-a-dev"
  }
}

# Tabla de rutas privadas de la zona B.
resource "aws_route_table" "private_b" {
  vpc_id = aws_vpc.inventario.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_b.id
  }

  tags = {
    Name = "inventario-rt-private-b-dev"
  }
}

# Asociaciones de subredes de computo.
resource "aws_route_table_association" "compute_a" {
  subnet_id      = aws_subnet.compute_a.id
  route_table_id = aws_route_table.private_a.id
}

resource "aws_route_table_association" "compute_b" {
  subnet_id      = aws_subnet.compute_b.id
  route_table_id = aws_route_table.private_b.id
}

# Asociaciones de subredes de aplicaciones.
resource "aws_route_table_association" "app_a" {
  subnet_id      = aws_subnet.app_a.id
  route_table_id = aws_route_table.private_a.id
}

resource "aws_route_table_association" "app_b" {
  subnet_id      = aws_subnet.app_b.id
  route_table_id = aws_route_table.private_b.id
}

# Tabla de rutas aislada para la base de datos.
resource "aws_route_table" "data" {
  vpc_id = aws_vpc.inventario.id

  tags = {
    Name = "inventario-rt-data-dev"
  }
}

# Asociaciones de las subredes de datos.
resource "aws_route_table_association" "data_a" {
  subnet_id      = aws_subnet.data_a.id
  route_table_id = aws_route_table.data.id
}

resource "aws_route_table_association" "data_b" {
  subnet_id      = aws_subnet.data_b.id
  route_table_id = aws_route_table.data.id
}