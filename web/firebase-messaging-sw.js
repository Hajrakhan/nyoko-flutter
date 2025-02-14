importScripts("https://www.gstatic.com/firebasejs/9.0.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.0.0/firebase-messaging-compat.js");
importScripts("https://www.gstatic.com/firebasejs/11.0.2/firebase-analytics.js");
firebase.initializeApp({
    apiKey: "AIzaSyBlPdR2n1ENbzstc0dCtwxHOrT3VwygM0o",
    authDomain: "nyoko-c6c4d.firebaseapp.com",
    projectId: "nyoko-c6c4d",
    storageBucket: "nyoko-c6c4d.firebasestorage.app",
    messagingSenderId: "757625573314",
    appId: "1:757625573314:web:4a4b2812c4ea1f82f8d05b",
    measurementId: "G-4VDGBN398S"
});
const analytics = getAnalytics(app);
const messaging = firebase.messaging();

// Optional but recommended: Log background messages
self.addEventListener('push', function (event) {
    const payload = event.data?.json();
    console.log(payload);
    if (payload) {
        const options = {
            body: payload.notification.body,
            icon: payload.notification.icon,
            badge: payload.notification.badge,
            data: payload.data,
            actions: [{
                action: 'open',
                title: 'Open',
                url: payload.data.url
            }]
        };

        event.waitUntil(
            self.registration.showNotification(payload.notification.title, options)
        );
    }
});

messaging.onBackgroundMessage(function (payload) {
    console.log(payload);
    const options = {
        body: payload.notification.body,
        icon: payload.notification.icon,
        badge: payload.notification.badge,
        data: payload.data,
        actions: [{
            action: 'open',
            title: 'Open',
            url: payload.data.url
        }]
    };

    self.registration.showNotification(payload.notification.title, options);
});
