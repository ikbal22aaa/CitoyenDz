const functions = require('firebase-functions');
const admin = require('firebase-admin');
const vision = require('@google-cloud/vision').v1;

admin.initializeApp();
const db = admin.firestore();

const CATEGORY_KEYWORDS = {
  'Nid-de-poule': ['pothole', 'hole', 'crack', 'asphalt', 'road damage', 'nid-de-poule', 'trou', 'chaussée dégradée'],
  'Lampadaire cassé': ['streetlight', 'lamp post', 'broken light', 'lampadaire', 'éclairage', 'réverbère', 'luminaire'],
  'Égout bouché': ['sewer', 'drain', 'blocked', 'égout', 'canalisation', 'égout bouché', 'eau usée'],
  'Graffiti': ['graffiti', 'spray paint', 'vandalism', 'tag', 'graffiti', 'tag sauvage'],
  'Trottoir endommagé': ['sidewalk', 'pavement', 'broken tile', 'trottoir', 'pavé', 'dalle cassée'],
  'Panneau de signalisation abîmé': ['sign', 'road sign', 'traffic sign', 'panneau', 'signalisation'],
  'Dépôt sauvage': ['trash', 'illegal dumping', 'waste', 'dépôt sauvage', 'déchet', 'encombrant'],
  'Espace vert négligé': ['park', 'garden', 'overgrown', 'parc', 'jardin', 'espace vert', 'végétation'],
};

// Analyze image with Google Cloud Vision and categorize the issue
exports.analyzeImage = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required');
  }

  const imageUrl = data.imageUrl;
  if (!imageUrl) {
    throw new functions.https.HttpsError('invalid-argument', 'Image URL required');
  }

  try {
    const client = new vision.ImageAnnotatorClient();
    const [result] = await client.labelDetection(imageUrl);
    const labels = result.labelAnnotations.map(l => l.description.toLowerCase());

    let bestCategory = 'Autre';
    let bestScore = 0;

    for (const [category, keywords] of Object.entries(CATEGORY_KEYWORDS)) {
      const score = labels.filter(l => keywords.some(k => l.includes(k))).length;
      if (score > bestScore) {
        bestScore = score;
        bestCategory = category;
      }
    }

    return { category: bestCategory, confidence: bestScore > 0 ? bestScore / keywords.length : 0, labels };
  } catch (error) {
    console.error('Vision API error:', error);
    return { category: 'Autre', confidence: 0, labels: [] };
  }
});

// Route a new report to the appropriate municipal service
exports.routeReport = functions.firestore
  .document('reports/{reportId}')
  .onCreate(async (snap, context) => {
    const report = snap.data();
    const serviceName = report.municipalityService || 'Service municipal';

    console.log(`Routing report ${context.params.reportId} to ${serviceName}`);

    try {
      // Log the routing action
      await db.collection('routing_log').add({
        reportId: context.params.reportId,
        serviceName,
        category: report.category,
        address: report.address,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        method: 'email',
      });

      // In a production environment, you would:
      // 1. Look up the municipality's contact info from Firestore
      // 2. Send an email via SendGrid/Mailgun/Nodemailer
      // 3. Or send an SMS via Twilio
      // 4. Or call an external API if the municipality provides one

      console.log(`Report ${context.params.reportId} routed successfully`);
    } catch (error) {
      console.error('Routing error:', error);
    }
  });

// Auto-assign "Premier signalement" badge when user creates first report
exports.checkFirstReportBadge = functions.firestore
  .document('reports/{reportId}')
  .onCreate(async (snap, context) => {
    const report = snap.data();
    const userId = report.userId;

    const userDoc = await db.collection('users').doc(userId).get();
    if (!userDoc.exists) return;

    const userData = userDoc.data();
    const reportCount = (userData.reportsCount || 0) + 1;

    // Check for badges
    const badgesSnap = await db.collection('badges').get();
    const badgesToAward = [];

    for (const doc of badgesSnap.docs) {
      const badge = doc.data();
      if (!userData.badgeIds || !userData.badgeIds.includes(doc.id)) {
        if (reportCount >= (badge.criteriaReports || 999) &&
            (userData.resolvedCount || 0) >= (badge.criteriaResolved || 999)) {
          badgesToAward.push({
            id: doc.id,
            points: badge.points || 0,
          });
        }
      }
    }

    if (badgesToAward.length > 0) {
      await db.collection('users').doc(userId).update({
        badgeIds: admin.firestore.FieldValue.arrayUnion(badgesToAward.map(b => b.id)),
        points: admin.firestore.FieldValue.increment(badgesToAward.reduce((sum, b) => sum + b.points, 0)),
      });
    }
  });

// Send notification when report status changes
exports.onReportStatusChange = functions.firestore
  .document('reports/{reportId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status === after.status) return;

    const statusLabels = {
      'pending': 'Fix Pending - En attente de prise en charge',
      'in_progress': 'In Progress - Prise en charge par le service municipal',
      'resolved': 'Resolved - Problème résolu !',
    };

    // Notify the report creator
    const message = {
      notification: {
        title: `Signalement #${context.params.reportId.slice(0, 8)}`,
        body: `Statut mis à jour : ${statusLabels[after.status] || after.status}`,
      },
      topic: `user_${after.userId}`,
    };

    try {
      await admin.messaging().send(message);
    } catch (error) {
      console.log('Push notification not sent (may not be configured):', error.message);
    }
  });
