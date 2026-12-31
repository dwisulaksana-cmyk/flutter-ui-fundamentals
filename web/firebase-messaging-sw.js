// Nama: Made Dwi Sulaksana
// NIM: 2415051047

importScripts(
  'https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js',
);
importScripts(
  'https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js',
);

firebase.initializeApp({
  apiKey: 'AIzaSyC8CtqOUvmIMSexrNutx90QW0GLjc8ILMU',
  authDomain: 'kosfinder-ef844.firebaseapp.com',
  projectId: 'kosfinder-ef844',
  storageBucket: 'kosfinder-ef844.firebasestorage.app',
  messagingSenderId: '68787931538',
  appId: '1:68787931538:web:36c90b396a12c27804194b',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const notification = payload.notification || {};
  const title = notification.title || 'KosFinder';
  const options = {
    body: notification.body || '',
    icon: '/favicon.png',
  };

  self.registration.showNotification(title, options);
});
