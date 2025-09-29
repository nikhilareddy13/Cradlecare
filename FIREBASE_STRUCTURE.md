# Firebase Database Structure for Parenting App

This document outlines the complete Firebase Firestore structure for the shared family parenting app.

## Main Collections

### 1. `families` Collection
**Document ID**: Family Code (e.g., "ABC123")

```
families/{familyCode}/
├── babyName: string
├── babyDob: timestamp
├── babyGender: string
├── familyCode: string
├── createdAt: timestamp
├── createdBy: string
├── emergencyHealthInfo: string
└── subcollections/
    ├── medical_records/
    ├── shared_notes/
    ├── photos/
    ├── feeding_logs/
    ├── diaper_changes/
    ├── sleep_sessions/
    ├── growth_tracking/
    ├── milestones/
    ├── vaccination_records/
    ├── reminders/
    ├── todo_tasks/
    ├── shopping_lists/
    ├── bathing_history/
    ├── bathing_stories/
    ├── cry_analysis/
    └── user_preferences/
```

### 2. Subcollections Structure

#### `medical_records/`
```
{
  doctor: string,
  reason: string,
  diagnosis: string,
  medications: string,
  notes: string,
  visitDate: timestamp,
  followUpDate: timestamp,
  images: array[string],
  createdBy: string,
  createdByUid: string,
  updatedAt: timestamp
}
```

#### `shared_notes/`
```
{
  title: string,
  content: string,
  category: string,
  pinned: boolean,
  authorUID: string,
  authorName: string,
  timestamp: timestamp
}
```

#### `photos/`
```
{
  url: string,
  uploadedBy: string,
  uploadedByName: string,
  uploadedAt: timestamp,
  month: number,
  caption: string,
  favorite: boolean,
  milestone: boolean,
  comments: array[object]
}
```

#### `feeding_logs/`
```
{
  type: string, // "breastfeeding", "bottle", "solid"
  amount: number,
  duration: number,
  notes: string,
  timestamp: timestamp,
  loggedBy: string,
  loggedByName: string
}
```

#### `diaper_changes/`
```
{
  type: string, // "wet", "dirty", "both"
  timestamp: timestamp,
  notes: string,
  changedBy: string,
  changedByName: string
}
```

#### `sleep_sessions/`
```
{
  startTime: timestamp,
  endTime: timestamp,
  duration: number,
  quality: string,
  location: string,
  notes: string,
  loggedBy: string,
  loggedByName: string
}
```

#### `growth_tracking/`
```
{
  month: number,
  weight: number,
  height: number,
  headCircumference: number,
  notes: string,
  recordedAt: timestamp,
  recordedBy: string,
  recordedByName: string
}
```

#### `milestones/`
```
{
  title: string,
  description: string,
  achievedDate: timestamp,
  month: number,
  category: string,
  photos: array[string],
  notes: string,
  recordedBy: string,
  recordedByName: string
}
```

#### `vaccination_records/`
```
{
  vaccineName: string,
  dateGiven: timestamp,
  nextDueDate: timestamp,
  doctor: string,
  location: string,
  batchNumber: string,
  sideEffects: string,
  notes: string,
  recordedBy: string,
  recordedByName: string
}
```

#### `reminders/`
```
{
  title: string,
  category: string,
  dateTime: timestamp,
  isRecurring: boolean,
  recurringType: string,
  createdBy: string,
  createdAt: timestamp
}
```

#### `todo_tasks/`
```
{
  title: string,
  category: string,
  priority: string,
  assignedTo: string,
  dueDate: timestamp,
  notes: string,
  completed: boolean,
  createdBy: string,
  createdAt: timestamp,
  updatedAt: timestamp,
  updatedBy: string
}
```

#### `shopping_lists/items/`
```
{
  name: string,
  quantity: number,
  category: string,
  notes: string,
  assignedTo: string,
  priority: boolean,
  linkUrl: string,
  purchased: boolean,
  createdBy: string,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

#### `bathing_history/`
```
{
  month: number,
  mood: string,
  note: string,
  timestamp: timestamp
}
```

#### `bathing_stories/`
```
{
  month: number,
  story: string,
  timestamp: timestamp
}
```

#### `cry_analysis/`
```
{
  audioUrl: string,
  analysis: object,
  timestamp: timestamp,
  duration: number,
  predictedReason: string,
  confidence: number,
  actualReason: string,
  notes: string,
  analyzedBy: string,
  analyzedByName: string
}
```

#### `user_preferences/{userId}/`
```
favorites/
├── {reactionId}: { addedAt: timestamp }

reactionNotes/
├── {reactionId}: { note: string, updatedAt: timestamp }
```

### 3. Global Collections

#### `baby_reactions/`
Global collection for baby reaction solutions and tips
```
{
  title: string,
  category: string,
  summary: string,
  detailed_solution: string,
  emergency: boolean,
  mediaUrls: array[string]
}
```

#### `baby_guides/`
Month-specific baby care guides
```
baby_guides/month_{1-12}/
{
  tips: array[string],
  videos: array[object],
  faqs: array[object],
  warnings: array[string],
  emergency: array[string],
  checklist: array[object]
}
```

#### `baby_handling_community/`
Community Q&A for each month
```
baby_handling_community/month_{1-12}/posts/
{
  question: string,
  author: string,
  createdAt: timestamp,
  answers: array[object]
}
```

## Security Rules

All family data should be protected with Firebase Security Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow users to read/write their own family data
    match /families/{familyCode} {
      allow read, write: if request.auth != null && 
        (resource.data.members[request.auth.uid] == true || 
         request.auth.uid in resource.data.memberIds);
      
      match /{document=**} {
        allow read, write: if request.auth != null && 
          (get(/databases/$(database)/documents/families/$(familyCode)).data.members[request.auth.uid] == true ||
           request.auth.uid in get(/databases/$(database)/documents/families/$(familyCode)).data.memberIds);
      }
    }
    
    // Global read-only collections
    match /baby_reactions/{document} {
      allow read: if request.auth != null;
    }
    
    match /baby_guides/{document=**} {
      allow read: if request.auth != null;
    }
    
    match /baby_handling_community/{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Data Sharing

All data is automatically shared among family members who have access to the same family code. Each family member can:

- View all family data
- Add new records
- Edit records they created
- Delete records they created (with appropriate permissions)
- Add personal notes and favorites (stored in user_preferences)

## Backup and Export

Consider implementing:
- Regular automated backups
- PDF export functionality for medical records
- Photo album exports
- Growth chart exports