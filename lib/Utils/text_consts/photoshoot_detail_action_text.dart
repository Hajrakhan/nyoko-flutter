List statusGuidesUser = [
  {
    'status': 'Pending',
    'description':
        'Booking is currently pending with the Photographer and a response should be received within 24 hours. In case of no response within the time-period, your booking will be rejected automatically.'
  },
  {
    'status': 'Confirmed',
    'description':
        'Booking is confirmed.  Your photos will be shared here once the photoshoot has been conducted and the photos have been delivered by the photographer.',
  },
  {
    'status': 'Withdrawn',
    'description':
        'You have withdrawn this booking and the photographer will be notified accordingly. To book again please initiate a new booking.',
  },
  {
    'status': 'Delivered',
    'description':
        'Photoshoot has been conducted and photographer has shared the pictures. Please review the pictures and, once satisfied, mark the booking as complete.',
  },
  {
    'status': 'Discarded',
    'description':
        'This booking was revised and so this version has been discarded.',
  },
  {
    'status': 'Cancelled',
    'description':
        'This booking has unfortunately been cancelled by the photographer. To find out why you can message the photographer through the app.',
  },
  {
    'status': 'Rejected',
    'description':
        'The photographer has declined this booking request. Please try booking another photographer instead.',
  },
  {
    'status': 'Expired',
    'description':
        'Booking request has expired due to no response from the photographer. Please try booking another photographer instead.',
  },
  {
    'status': 'Completed',
    'description':
        'This photoshoot has been successfully completed. Don’t forget to rate and review the photographer. Once both parties have left reviews your reviews will become visible.',
  }
];

//list of action guides for photographer side status
List statusGuidesPhotographer = [
  {
    'status': 'Pending',
    'description':
        'You have received a booking. Please respond as soon as possible. Booking will be automatically rejected 24 hours after the booking request is received.',
  },
  {
    'status': 'Confirmed',
    'description':
        'Booking is confirmed. Please ensure you arrive at the correct location at the right time fully equipped.',
  },
  {
    'status': 'Discarded',
    'description':
        'This booking was revised and so this version has been discarded.',
  },
  {
    'status': 'Withdrawn',
    'description':
        'Booking has unfortunately been withdrawn by the client. No further action is required. To find out why you may message the client through the app.',
  },
  {
    'status': 'Delivered',
    'description':
        'You have successfully delivered the pictures to the client. Once reviewed, they will mark the booking as completed.',
  },
  {
    'status': 'Cancelled',
    'description':
        'This booking has been cancelled by you. Please note that we take booking cancellations seriously and this may have a negative impact on your account.',
  },
  {
    'status': 'Rejected',
    'description':
        'This booking has been rejected by you. As a courtesy, please let the client know why by messaging them through the app.',
  },
  {
    'status': 'Expired',
    'description':
        'This booking request has expired as we did not receive a request from you within 24 hours. Please note that we take booking cancellations seriously and this may have a negative impact on your account.',
  },
  {
    'status': 'Completed',
    'description':
        'This photoshoot has successfully been completed. Don’t forget to rate and review the client. Once both parties have left reviews your reviews will become visible.',
  },
];
