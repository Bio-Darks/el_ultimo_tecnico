# ADR 0008 — Clientes procedurales con cara y horror por tensión

- Estado: aceptada
- Fecha: 2026-12-01

## Contexto

El cliente actual es un actor procedural de caja y esfera: cabeza de 8×5 segmentos, ojos y boca como cajas negras, piel de color plano y cuerpo rectangular. La cara no admite expresiones y la luz clave la sobreexpone. Además, `walk_in()` fijaba `rotation.y = -18.0`, que en Godot son radianes: el cliente caminaba girado unos 98° respecto a su dirección real.

El usuario pide mejores modelos y texturas, sobre todo en la cara, y animaciones faciales terroríficas que no afecten a todos los clientes.

## Opciones consideradas

1. **Híbrido procedural**
   - Cabeza y cuerpo low-poly construidos por código, con un plano facial texturizado y ojos, cejas y mandíbula 3D.
   - Pros: mantiene el pipeline procedural y la estética PS1; sin licencias externas; escalable por datos; permite microexpresiones y horror.
   - Contras: más código de arte y ajuste fino; riesgo de muñeco si la cara no se pule.

2. **Cara 2D clásica PS1**
   - Cara pintada en un plano sobre una cabeza 3D, con expresiones por frames de textura.
   - Pros: mucho control expresivo y terror con poco coste; muy de la época.
   - Contras: se aplana al mirar de perfil; exige disimular con geometría y encuadre.

3. **Assets externos (Blender/CC0)**
   - Pros: acabado inmediato.
   - Contras: licencias, estilo distinto al taller, rigs y animaciones por integrar, más peso y dependencia. Rompe el pipeline procedural acordado en el ADR 0004.

## Decisión

- **Híbrido procedural** para todos los clientes actuales (11 perfiles):
  - Cuerpo y cabeza low-poly con silueta, cuello, manos con pulgar, calzado y ropa con costuras.
  - Atlas facial procedural de **128×128** (piel, ojeras, barba, cicatrices, labios), manteniendo el filtro nearest y el look PS1.
  - Ojos 3D con esclerótica, iris y pupila; párpados y cejas animables; mandíbula separada con cavidad y dientes.
  - Variantes por datos: complexión, altura, tono de piel, pelo, ropa, accesorios y rasgos.
- **Horror condicionado por la tensión**, no por un cliente fijo:
  - La tensión sube al bajar la paciencia y con la presión del edificio.
  - Cada arquetipo tiene su umbral: el Rival es el más propenso; los clientes normales, los menos.
  - La cara pasa por estados `calm`, `tense`, `uncanny` y `horror`; el horror pleno es un momento, no el estado por defecto.
  - No todos los clientes lo alcanzan en una partida: depende de cómo los trates.
- **Planos cortos** de cámara en la llegada y en los momentos de horror, para que las expresiones se lean.
- La lógica de tensión y estados vive en `src/core/client_presence.gd`, con pruebas unitarias.
- El rostro pesa más que el resto del modelo: 128 px solo para la cara; el cuerpo sigue en 64 px.

## Consecuencias

- Nuevos módulos: `ClientBody`, `ClientFace`, `ClientLooks` y `ClientPresence`; `ProcTextures` gana piel, tela, pelo y atlas facial.
- El rediseño sustituye por completo la geometría del cliente actual; la API de `ClientActor` se conserva.
- La orientación se corrige calculando el yaw desde la dirección de marcha; el modelo mira a +Z.
- Más trabajo de ajuste visual y capturas de verificación. El horror debe ser legible a la distancia de la cámara; si no, se exagera la expresión o se usa el plano corto.
- Rendimiento: un solo cliente en pantalla, mallas pequeñas y texturas de 64/128 px; sin impacto esperado.
- Riesgo aceptado: el híbrido puede caer en un uncanny no intencionado. Se itera con capturas antes de dar el arte por cerrado.
