List statusGuidesUser = [
  {
    'status': 'Pending',
    'description':
        'Booking is currently pending with the Photographer and a response should be received within 24 hours. In case of no response within the time-period, your booking will be rejected automatically.”'
  },
  {
    'status': 'Confirmed',
    'description':
        'Your booking is confirmed. Please wait for the photographer to deliver your photoshoot.',
  },
  {
    'status': 'Withdrawn',
    'description':
        'Your booking has been withdrawn by you. The photographer will be notified.',
  },
  {
    'status': 'Delivered',
    'description': 'Your booking is delivered. Please complete the photoshoot.',
  },
  {
    'status': 'Discarded',
    'description': 'This booking request has been revised.',
  },
  {
    'status': 'Cancelled',
    'description':
        'Your photoshoot has been cancelled. Please contact the photographer for more information.',
  },
  {
    'status': 'Rejected',
    'description':
        'Your booking is rejected. Please try again with another photographer.',
  },
  {
    'status': 'Expired',
    'description':
        'Your booking offer has expired due to no response from the photographer. Please contact the photographer for more information.',
  },
  {
    'status': 'Completed',
    'description':
        'Your booking is completed. You can download the photoshoot from the download button.',
  }
];

//list of action guides for photographer side status
List statusGuidesPhotographer = [
  {
    'status': 'Pending',
    'description': 'Your booking is pending.',
  },
  {
    'status': 'Confirmed',
    'description':
        'your booking has been confirmed, please arrive at the location on time.',
  },
  {
    'status': 'Discarded',
    'description': 'This booking request has been revised.',
  },
  {
    'status': 'Withdrawn',
    'description': 'Your booking has been withdrawn by the client.',
  },
  {
    'status': 'Delivered',
    'description': 'Your photoshoot has been delivered.',
  },
  {
    'status': 'Cancelled',
    'description': 'Your photoshoot has been cancelled by you.',
  },
  {
    'status': 'Rejected',
    'description': 'Your have rejected the booking.',
  },
  {
    'status': 'Expired',
    'description':
        'Your booking offer has been expired because of no response from client, please contact the client for more information.',
  },
  {
    'status': 'Completed',
    'description':
        'Your booking is complete, please rate and review the client.',
  },
];
