// functions/index.js

// 1. Importar las librerías de Firebase
const functions = require('firebase-functions');
const admin = require('firebase-admin');

// 2. Inicializar la app de Firebase
admin.initializeApp();
const db = admin.firestore();

// -----------------------------------------------------------
// FUNCIÓN: calculateReservationCost (Llamada desde Flutter)
// -----------------------------------------------------------

exports.calculateReservationCost = functions.https.onCall(async (data, context) => {

    // **A. Seguridad: Verificar autenticación**
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'Se requiere autenticación.');
    }

    const customerId = context.auth.uid;

    // **B. Obtener datos de la solicitud de Flutter**
    const { rawStart, rawEnd, vehicleId, branchSpaceId } = data;

    // Convertir a objetos Date
    const startTime = new Date(rawStart);
    const endTime = new Date(rawEnd);

    // **C. Validación de Fechas**
    if (startTime >= endTime || startTime < new Date()) {
        throw new functions.https.HttpsError('invalid-argument', 'El período de tiempo no es válido.');
    }

    // **D. Cálculo de Duración (Cobra la hora completa)**
    const durationMs = endTime.getTime() - startTime.getTime();
    // 3,600,000 milisegundos = 1 hora. Math.ceil redondea hacia arriba.
    const durationHours = Math.ceil(durationMs / 3600000);

    // **E. Obtención de la Tarifa por Hora (Lectura Segura desde DB)**
    let hourlyRate = 0;
    try {
        // 1. Obtener el tipo de vehículo
        const vehicleDoc = await db.collection('vehicles').doc(vehicleId).get();
        if (!vehicleDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Vehículo no registrado.');
        }

        const typeId = vehicleDoc.data().type_id;

        // 2. Obtener la tarifa base
        const typeDoc = await db.collection('vehicle_types').doc(typeId).get();
        // Asegúrate de que tu campo se llame 'hourlyRate' en Firestore
        hourlyRate = typeDoc.data().hourlyRate || 0;

    } catch (error) {
        console.error("Error al obtener tarifas:", error);
        throw new functions.https.HttpsError('internal', 'Error al consultar tarifas.');
    }

    // **F. Cálculo del Costo Final**
    const estimatedCost = durationHours * hourlyRate;

    // **G. Creación de la Reserva (Registro Seguro en Firestore)**
    const reservationData = {
        customerId: customerId,
        vehicleId: vehicleId,
        branchSpaceId: branchSpaceId,
        startTime: admin.firestore.Timestamp.fromDate(startTime),
        endTime: admin.firestore.Timestamp.fromDate(endTime),
        status: 'pending_payment',
        estimatedCost: estimatedCost,
        createdAt: admin.firestore.FieldValue.serverTimestamp()
    };

    const newReservationRef = db.collection('reservations').doc();
    await newReservationRef.set(reservationData);

    // **H. Respuesta a Flutter**
    return {
        reservationId: newReservationRef.id,
        estimatedCost: estimatedCost,
        durationHours: durationHours
    };
});