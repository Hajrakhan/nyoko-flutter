importScripts("https://www.gstatic.com/firebasejs/11.0.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/11.0.1/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: "AIzaSyBlPdR2n1ENbzstc0dCtwxHOrT3VwygM0o",
    authDomain: "nyoko-c6c4d.firebaseapp.com",
    projectId: "nyoko-c6c4d",
    storageBucket: "nyoko-c6c4d.firebasestorage.app",
    messagingSenderId: "757625573314",
    appId: "1:757625573314:web:4a4b2812c4ea1f82f8d05b",
    measurementId: "G-4VDGBN398S"
});
// Necessary to receive background messages:
const messaging = firebase.messaging().usePublicVapidKey(
    "BPbzjYTkD7G0iYOmpeGlRBlCRnIIP-_va6Oe-9fACjCqvB6mzfRzSRQY7T2cwHlc-8MZEZKGOdDLhXxUmvVXoEs"
);

// Optional:
messaging.onBackgroundMessage((m) => {

});
