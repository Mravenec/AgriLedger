Nombre de la aplicación: AgriLedger

Protocolo: AgriLedger Protocol

Contrato: AgriLedger Core Contract

NFTs: AgriLedger Assets

Token de fees: STRK (nativo)

________________________________________
# Especificación exhaustiva del sistema Web3 para inversión en ganadería (Starknet)

## 1. Propósito del documento

Este documento define **de forma exhaustiva, precisa y accionable** los pasos, componentes y reglas necesarias para que una herramienta de desarrollo autónomo (como Windsurf) pueda **implementar el sistema completo**, sin ambigüedades ni decisiones implícitas.

La meta es construir una **aplicación Web3** sobre **Starknet** que permita:

* Inversión en ganado (vacas) mediante STRK
* Distribución automática de ganancias
* Uso de NFTs como representación de activos y participaciones
* Integración con pagos fiat mediante pasarela externa

Este documento es la **fuente de verdad funcional y técnica**.

---

## 2. Principios fundamentales (no negociables)

1. La blockchain es la fuente de verdad
2. El contrato inteligente controla el dinero
3. La app y el backend nunca custodian fondos
4. Las reglas económicas son inmutables
5. Todo actor es una dirección de wallet
6. Testnet se completa antes de mainnet

---

## 3. Arquitectura general del sistema

### 3.1 Componentes

El sistema se compone de cuatro capas:

1. Contrato inteligente único en Starknet
2. Backend tradicional (API)
3. Base de datos off-chain
4. Frontend Web

---

## 4. Contrato inteligente (núcleo del sistema)

### 4.1 Alcance del contrato

El contrato único debe encargarse de:

* Registrar vacas
* Recibir inversiones en STRK
* Registrar participaciones
* Emitir NFTs
* Gestionar estados de vacas
* Ejecutar distribución automática

No debe:

* Acceder a bases de datos
* Llamar APIs externas
* Tomar decisiones humanas

---

### 4.2 Entidades on-chain

#### 4.2.1 Vaca

Cada vaca debe tener:

* ID único
* NFT asociado
* Estado (etapa)
* Cuidador asignado
* Historial de etapas
* Estado económico (abierta, cerrada, vendida)

#### 4.2.2 Inversión

Cada inversión debe registrar:

* Dirección del inversor
* ID de la vaca
* Monto en STRK
* Porcentaje calculado
* Estado (activa, liquidada)

#### 4.2.3 Roles

* Creador del sistema
* Cuidador del ganado
* Inversor

Cada rol es solo una dirección, sin privilegios ocultos.

---

### 4.3 NFTs

#### 4.3.1 NFT de vaca

* Un NFT por vaca
* Representa el activo físico
* Evoluciona por etapas

#### 4.3.2 NFT de inversión

* Un NFT por inversión
* Representa participación económica
* Puede ser transferible o no, según diseño

---

### 4.4 Reglas económicas

Las siguientes reglas deben definirse al desplegar:

* Porcentaje fijo del creador
* Porcentaje fijo del cuidador
* Fórmula de reparto a inversores
* Momento de liberación de fondos

Estas reglas no pueden modificarse luego.

---

## 5. Flujo de dinero

1. El inversor paga (tarjeta o cripto)
2. El sistema recibe STRK
3. STRK se transfiere al contrato
4. El contrato registra la inversión
5. El dinero queda bloqueado
6. Al vender la vaca:

   * Se ejecuta la fórmula
   * Se pagan todas las partes

---

## 6. Testnet (fase obligatoria)

### 6.1 Preparación

* Crear múltiples wallets:

  * Inversores
  * Cuidador
  * Creador
* Obtener STRK de testnet desde faucet

---

### 6.2 Pruebas funcionales

Debe probarse:

1. Registro de vacas
2. Asignación de cuidador
3. Inversión desde múltiples wallets
4. Emisión correcta de NFTs
5. Evolución de estados
6. Simulación de venta
7. Distribución correcta de STRK

Cualquier error bloquea el paso a mainnet.

---

## 7. Backend (off-chain)

### 7.1 Responsabilidades

El backend debe:

* Escuchar eventos del contrato
* Persistir datos derivados
* Exponer API de lectura
* Nunca tomar decisiones económicas

---

### 7.2 Base de datos

La base de datos debe almacenar:

* Metadata de vacas
* Historial detallado
* Información descriptiva
* Relaciones usuario–NFT

Debe poder reconstruirse 100% desde la blockchain.

---

## 8. Pasarela de pago fiat

### 8.1 Alcance

* Uso de proveedor on-ramp
* Pago con tarjeta
* Conversión automática a STRK

### 8.2 Flujo

1. Usuario paga con tarjeta
2. Proveedor convierte a STRK
3. STRK llega a wallet o contrato
4. Backend recibe confirmación
5. Se registra inversión

---

## 9. Frontend

### 9.1 Funciones

* Conectar wallet
* Mostrar vacas disponibles
* Mostrar NFTs del usuario
* Mostrar inversiones y ganancias

El frontend nunca calcula dinero.

---

## 10. Mainnet

Solo después de:

* Pruebas completas
* Auditoría
* Validación legal

Pasos:

1. Despliegue en Starknet mainnet
2. Publicación de reglas
3. Inicio de operación real

---

## 11. Seguridad

Requisitos mínimos:

* Protección contra doble pago
* Validación de estados
* Imposibilidad de retiro arbitrario
* Manejo de errores explícito

---

## 12. Criterio de éxito

El sistema es correcto si:

* Nadie puede robar fondos
* Todos los pagos son automáticos
* Todo es verificable públicamente
* El creador no tiene control manual

---

## 13. Regla final

Si algo no está definido aquí:

* No se implementa
* No se asume
* Se detiene el desarrollo

Este documento es ley.
