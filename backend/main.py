from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from database import get_db_connection
from typing import Optional, List

app = FastAPI(title="Pro Reformas Backend API")

# Configurar CORS para permitir que la app Flutter se conecte
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # En producción cambiar por los dominios reales
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ---------------------------------------------------------
# MODELOS PYDANTIC
# ---------------------------------------------------------
class ServicioCreate(BaseModel):
    nombre: str
    descripcion: Optional[str] = None
    precio_base: Optional[float] = None
    imagen_portada: Optional[str] = None
    activo: bool = True

class ContactoCreate(BaseModel):
    nombre: str
    email: str
    telefono: Optional[str] = None
    asunto: Optional[str] = None
    mensaje: str

class DetallePresupuestoCreate(BaseModel):
    concepto: str
    cantidad: float
    precio_unitario: float

class PresupuestoCreate(BaseModel):
    nombre_cliente: str
    email: str
    telefono: Optional[str] = None
    direccion: Optional[str] = None
    localidad: Optional[str] = None
    observaciones: Optional[str] = None
    estado: str = "pendiente"
    total: float = 0.0
    detalles: List[DetallePresupuestoCreate] = []

# ---------------------------------------------------------
# RUTAS DE SERVICIOS
# ---------------------------------------------------------
import urllib.request
import json

@app.get("/servicios")
def obtener_servicios():
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT id, nombre, descripcion, imagen_portada, activo FROM servicios WHERE activo = TRUE")
            servicios = cursor.fetchall()
            
        resultado = []
        for s in servicios:
            img_url = s.get("imagen_portada") or ""
            resultado.append({
                "id_servicio": s.get("id"),
                "nombre": s.get("nombre"),
                "descripcion": s.get("descripcion"),
                "imagen_portada": img_url,
                "activo": 1 if s.get("activo") else 0
            })
        return resultado
    except Exception as e:
        print(f"Error al obtener los servicios de la bd: {e}")
        return []
    finally:
        connection.close()

@app.post("/servicios")
def crear_servicio(servicio: ServicioCreate):
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            sql = "INSERT INTO servicios (nombre, descripcion, precio_base, imagen_portada, activo, created_at, updated_at) VALUES (%s, %s, %s, %s, %s, NOW(), NOW()) RETURNING id"
            cursor.execute(sql, (servicio.nombre, servicio.descripcion, servicio.precio_base, servicio.imagen_portada, servicio.activo))
            result = cursor.fetchone()
            new_id = result['id'] if result else None
            connection.commit()
            return {"mensaje": "Servicio creado exitosamente", "id": new_id}
    except Exception as e:
        connection.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        connection.close()

# ---------------------------------------------------------
# RUTAS DE CONTACTO
# ---------------------------------------------------------
@app.post("/contacto")
def enviar_contacto(contacto: ContactoCreate):
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            sql = "INSERT INTO contactos (nombre, email, telefono, asunto, mensaje, created_at, updated_at) VALUES (%s, %s, %s, %s, %s, NOW(), NOW())"
            cursor.execute(sql, (contacto.nombre, contacto.email, contacto.telefono, contacto.asunto, contacto.mensaje))
            connection.commit()
            return {"mensaje": "Mensaje enviado exitosamente"}
    except Exception as e:
        print(f"Error al guardar contacto: {e}")
        connection.rollback()
        raise HTTPException(status_code=500, detail="Error al enviar el mensaje de contacto")
    finally:
        connection.close()

# ---------------------------------------------------------
# RUTAS DE PRESUPUESTOS
# ---------------------------------------------------------
@app.post("/presupuestos")
def crear_presupuesto(presupuesto: PresupuestoCreate):
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            # Serializamos los detalles a JSON para la columna 'lineas'
            detalles_json = json.dumps([{"concepto": d.concepto, "cantidad": d.cantidad, "precio_unitario": d.precio_unitario} for d in presupuesto.detalles])
            
            sql = """
                INSERT INTO presupuestos 
                (cliente_nombre, cliente_email, cliente_telefono, direccion, ciudad, observaciones, total, subtotal, iva, fecha_presupuesto, estado, lineas, created_at, updated_at) 
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, CURRENT_DATE, %s, %s, NOW(), NOW()) RETURNING id
            """
            
            subtotal = presupuesto.total / 1.21
            iva = presupuesto.total - subtotal
            
            cursor.execute(sql, (
                presupuesto.nombre_cliente, 
                presupuesto.email, 
                presupuesto.telefono, 
                presupuesto.direccion,
                presupuesto.localidad,
                presupuesto.observaciones,
                presupuesto.total,
                subtotal,
                iva,
                presupuesto.estado,
                detalles_json
            ))
            result = cursor.fetchone()
            id_presupuesto = result['id'] if result else 0
            
            connection.commit()
            return {"mensaje": "Presupuesto enviado exitosamente", "id_presupuesto": id_presupuesto}
    except Exception as e:
        print(f"Error al guardar presupuesto: {e}")
        connection.rollback()
        raise HTTPException(status_code=500, detail="Error al crear el presupuesto")
    finally:
        connection.close()

@app.get("/presupuestos/{id_presupuesto}")
def obtener_presupuesto(id_presupuesto: int):
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT * FROM presupuestos WHERE id = %s", (id_presupuesto,))
            result = cursor.fetchone()
            if not result:
                raise HTTPException(status_code=404, detail="Presupuesto no encontrado")
            return result
    finally:
        connection.close()

@app.get("/")
def read_root():
    return {"mensaje": "API de Pro Reformas funcionando correctamente"}

@app.get("/conceptos")
def obtener_conceptos():
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            sql = """
            SELECT c.id, c.descripcion, c.precio_base, t.nombre as categoria 
            FROM conceptos c 
            JOIN tipos_presupuesto t ON c.tipo_presupuesto_id = t.id 
            WHERE c.activo = true 
            ORDER BY t.id ASC, c.id ASC
            """
            cursor.execute(sql)
            conceptos = cursor.fetchall()
            
            # Format numbers safely
            for c in conceptos:
                if 'precio_base' in c and c['precio_base'] is not None:
                    c['precio_base'] = float(c['precio_base'])
            
            return conceptos
    except Exception as e:
        print(f"Error al obtener los conceptos: {e}")
        return []
    finally:
        connection.close()

# ---------------------------------------------------------
# RUTAS DE PROYECTOS (ÁLBUMES Y FOTOS)
# ---------------------------------------------------------
@app.get("/proyectos")
def obtener_proyectos():
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            sql = """
            SELECT a.id, a.nombre, a.descripcion, a.categoria,
                   (SELECT url FROM fotos f WHERE f.album_id = a.id ORDER BY orden ASC, id ASC LIMIT 1) as imagen_url
            FROM albums a
            """
            cursor.execute(sql)
            albumes = cursor.fetchall()
            
        proyectos = []
        for album in albumes:
            image_url = album.get("imagen_url") or "https://via.placeholder.com/400x300?text=Sin+Imagen"
            
            cat = album.get("categoria")
            if not cat:
                titulo_upper = (album.get("nombre") or "").upper()
                if "COCINA" in titulo_upper:
                    cat = "COCINA"
                elif "BAÑO" in titulo_upper or "BANO" in titulo_upper:
                    cat = "BAÑOS"
                elif "INTEGRAL" in titulo_upper:
                    cat = "INTEGRAL"
                else:
                    cat = "TODOS"
            
            proyectos.append({
                "id": album.get("id"),
                "titulo": album.get("nombre", ""),
                "descripcion": album.get("descripcion", ""),
                "imageUrl": image_url,
                "categoria": cat
            })
            
        return proyectos
    except Exception as e:
        print(f"Error al obtener los proyectos de la bd: {e}")
        return []
    finally:
        connection.close()

@app.get("/proyectos/{id_album}/fotos")
def obtener_fotos_album(id_album: int):
    connection = get_db_connection()
    try:
        with connection.cursor() as cursor:
            sql = "SELECT id, url, descripcion, orden FROM fotos WHERE album_id = %s ORDER BY orden ASC, id ASC"
            cursor.execute(sql, (id_album,))
            fotos = cursor.fetchall()
            return fotos
    except Exception as e:
        print(f"Error al obtener las fotos del album: {e}")
        return []
    finally:
        connection.close()
