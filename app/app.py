import os
import json
import redis

from flask import Flask, render_template, request, redirect, flash, jsonify
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import func
from datetime import datetime, timezone

app = Flask(__name__)

app.config["SECRET_KEY"] = os.environ["SECRET_KEY"]
app.config["SQLALCHEMY_DATABASE_URI"] = os.environ["DATABASE_URL"]
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

db = SQLAlchemy(app)

cache = redis.Redis.from_url(
    os.getenv("REDIS_URL", "redis://redis:6379/0"),
    decode_responses=True,
    socket_connect_timeout=2,
    socket_timeout=2
)


# Modelos de la base de datos

class Sucursal(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    nombre = db.Column(db.String(100), unique=True, nullable=False)


class Producto(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    codigo = db.Column(db.String(30), unique=True, nullable=False)
    nombre = db.Column(db.String(100), nullable=False)
    categoria = db.Column(db.String(80), nullable=False)


class Inventario(db.Model):
    id = db.Column(db.Integer, primary_key=True)

    producto_id = db.Column(
        db.Integer, db.ForeignKey("producto.id"), nullable=False
    )

    sucursal_id = db.Column(
        db.Integer, db.ForeignKey("sucursal.id"), nullable=False
    )

    stock = db.Column(db.Integer, default=0, nullable=False)

    producto = db.relationship("Producto")
    sucursal = db.relationship("Sucursal")

    __table_args__ = (
        db.UniqueConstraint("producto_id", "sucursal_id"),
        db.CheckConstraint("stock >= 0")
    )


class Movimiento(db.Model):
    id = db.Column(db.Integer, primary_key=True)

    inventario_id = db.Column(
        db.Integer, db.ForeignKey("inventario.id"), nullable=False
    )

    tipo = db.Column(db.String(10), nullable=False)
    cantidad = db.Column(db.Integer, nullable=False)

    fecha = db.Column(
        db.DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc)
    )

    inventario = db.relationship("Inventario")


# Cache de indicadores

def limpiar_cache():
    try:
        cache.delete("indicadores")
    except redis.RedisError:
        pass


def obtener_indicadores():
    try:
        datos = cache.get("indicadores")

        if datos:
            return json.loads(datos)

    except redis.RedisError:
        pass

    indicadores = {
        "productos": Producto.query.count(),
        "sucursales": Sucursal.query.count(),
        "stock": db.session.query(
            func.sum(Inventario.stock)
        ).scalar() or 0,
        "movimientos": Movimiento.query.count()
    }

    try:
        cache.setex("indicadores", 60, json.dumps(indicadores))
    except redis.RedisError:
        pass

    return indicadores


# Rutas de la aplicacion

@app.route("/")
def inicio():
    return render_template(
        "index.html",
        indicadores=obtener_indicadores(),
        productos=Producto.query.order_by(Producto.nombre).all(),
        sucursales=Sucursal.query.order_by(Sucursal.nombre).all(),
        inventarios=Inventario.query.all(),
        movimientos=Movimiento.query.order_by(
            Movimiento.fecha.desc()
        ).limit(20).all()
    )


@app.route("/productos", methods=["POST"])
def registrar_producto():
    codigo = request.form.get("codigo", "").strip()
    nombre = request.form.get("nombre", "").strip()
    categoria = request.form.get("categoria", "").strip()

    if not codigo or not nombre or not categoria:
        flash("Complete todos los campos.", "danger")
        return redirect("/")

    if Producto.query.filter_by(codigo=codigo).first():
        flash("El codigo del producto ya existe.", "danger")
        return redirect("/")

    producto = Producto(
        codigo=codigo,
        nombre=nombre,
        categoria=categoria
    )

    db.session.add(producto)

    try:
        db.session.commit()
        limpiar_cache()
        flash("Producto registrado correctamente.", "success")

    except Exception:
        db.session.rollback()
        flash("No se pudo registrar el producto.", "danger")

    return redirect("/")


@app.route("/sucursales", methods=["POST"])
def registrar_sucursal():
    nombre = request.form.get("nombre", "").strip()

    if not nombre:
        flash("Ingrese el nombre de la sucursal.", "danger")
        return redirect("/")

    sucursal = Sucursal(nombre=nombre)
    db.session.add(sucursal)

    try:
        db.session.commit()
        limpiar_cache()
        flash("Sucursal registrada correctamente.", "success")

    except Exception:
        db.session.rollback()
        flash("La sucursal ya existe o no pudo registrarse.", "danger")

    return redirect("/")


@app.route("/movimientos", methods=["POST"])
def registrar_movimiento():
    try:
        producto_id = int(request.form["producto_id"])
        sucursal_id = int(request.form["sucursal_id"])
        cantidad = int(request.form["cantidad"])
        tipo = request.form["tipo"]

    except (ValueError, KeyError):
        flash("Datos incorrectos.", "danger")
        return redirect("/")

    if cantidad <= 0 or tipo not in ["ENTRADA", "SALIDA"]:
        flash("Movimiento no valido.", "danger")
        return redirect("/")

    try:
        inventario = Inventario.query.filter_by(
            producto_id=producto_id,
            sucursal_id=sucursal_id
        ).with_for_update().first()

        if not inventario:
            if tipo == "SALIDA":
                flash("No existe stock para este producto.", "danger")
                return redirect("/")

            inventario = Inventario(
                producto_id=producto_id,
                sucursal_id=sucursal_id,
                stock=0
            )

            db.session.add(inventario)
            db.session.flush()

        if tipo == "ENTRADA":
            inventario.stock += cantidad

        else:
            if inventario.stock < cantidad:
                db.session.rollback()
                flash("Stock insuficiente.", "danger")
                return redirect("/")

            inventario.stock -= cantidad

        movimiento = Movimiento(
            inventario_id=inventario.id,
            tipo=tipo,
            cantidad=cantidad
        )

        db.session.add(movimiento)
        db.session.commit()

        limpiar_cache()

        flash("Movimiento registrado correctamente.", "success")

    except Exception:
        db.session.rollback()
        flash("No se pudo registrar el movimiento.", "danger")

    return redirect("/")


# Endpoint utilizado por Docker y el balanceador AWS

@app.route("/health")
def health():
    try:
        db.session.execute(db.text("SELECT 1"))
        return jsonify({"status": "ok"}), 200

    except Exception:
        return jsonify({"status": "error"}), 503


@app.cli.command("init-db")
def inicializar_bd():
    db.create_all()
    print("Base de datos inicializada correctamente.")