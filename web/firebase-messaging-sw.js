// Firebase messaging service worker for Oscar Supermarkets
importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js');

// Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyDZw_HhFe0siQjUXX6zkIDsjZQx3oqzFa8",
  authDomain: "supermarekt-app.firebaseapp.com",
  projectId: "supermarekt-app",
  storageBucket: "supermarekt-app.firebasestorage.app",
  messagingSenderId: "247317277433",
  appId: "1:247317277433:web:52cbe22b054c20fd225028",
  measurementId: "G-6ZK72TWMSM"
};

// Initialize Firebase
firebase.initializeApp(firebaseConfig);

// Get messaging instance
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log('Received background message:', payload);

  const notificationTitle = payload.notification?.title || 'Oscar Supermarkets';
  const notificationOptions = {
    body: payload.notification?.body || 'You have a new notification',
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    tag: payload.data?.tag || 'default',
    data: payload.data,
    requireInteraction: true,
    actions: [
      {
        action: 'open',
        title: 'Open App'
      },
      {
        action: 'close',
        title: 'Close'
      }
    ]
  };

  // Show notification
  return self.registration.showNotification(notificationTitle, notificationOptions);
});

// Handle notification click
self.addEventListener('notificationclick', (event) => {
  console.log('Notification clicked:', event);

  event.notification.close();

  if (event.action === 'open') {
    // Open the app
    event.waitUntil(
      clients.openWindow('/')
    );
  } else if (event.action === 'close') {
    // Just close the notification
    event.notification.close();
  } else {
    // Default action - open the app
    event.waitUntil(
      clients.openWindow('/')
    );
  }
});

// Handle push event
self.addEventListener('push', (event) => {
  console.log('Push event received:', event);

  if (event.data) {
    const payload = event.data.json();
    const notificationTitle = payload.notification?.title || 'Oscar Supermarkets';
    const notificationOptions = {
      body: payload.notification?.body || 'You have a new notification',
      icon: '/icons/Icon-192.png',
      badge: '/icons/Icon-192.png',
      tag: payload.data?.tag || 'default',
      data: payload.data,
      requireInteraction: true,
      actions: [
        {
          action: 'open',
          title: 'Open App'
        },
        {
          action: 'close',
          title: 'Close'
        }
      ]
    };

    event.waitUntil(
      self.registration.showNotification(notificationTitle, notificationOptions)
    );
  }
});

// Handle install event
self.addEventListener('install', (event) => {
  console.log('Service Worker installed');
  self.skipWaiting();
});

// Handle activate event
self.addEventListener('activate', (event) => {
  console.log('Service Worker activated');
  event.waitUntil(self.clients.claim());
});
