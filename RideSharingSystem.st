"Ride Sharing System - Smalltalk (Pharo/Squeak)
File-in this code, then run: RideSharingDemo run."

Object subclass: #Ride
    instanceVariableNames: 'rideID pickupLocation dropoffLocation distance'
    classVariableNames: ''
    package: 'RideSharingSystem'.

Ride >> initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDistance
    rideID := anID.
    pickupLocation := aPickup.
    dropoffLocation := aDropoff.
    distance := aDistance.
    ^ self.

Ride >> rideID
    ^ rideID.

Ride >> pickupLocation
    ^ pickupLocation.

Ride >> dropoffLocation
    ^ dropoffLocation.

Ride >> distance
    ^ distance.

Ride >> rideType
    self subclassResponsibility.

Ride >> fare
    self subclassResponsibility.

Ride >> rideDetails
    ^ String streamContents: [ :s |
        s
            nextPutAll: 'RideID: '; nextPutAll: rideID; nextPutAll: ' | Type: '; nextPutAll: self rideType;
            nextPutAll: ' | From: '; nextPutAll: pickupLocation; nextPutAll: ' -> '; nextPutAll: dropoffLocation;
            nextPutAll: ' | Distance: '; nextPutAll: distance asFloat printString; nextPutAll: ' mi';
            nextPutAll: ' | Fare: $'; nextPutAll: (self fare asFloat roundTo: 0.01) printString ].


Ride subclass: #StandardRide
    instanceVariableNames: 'perMileRate'
    classVariableNames: ''
    package: 'RideSharingSystem'.

StandardRide >> initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDistance perMileRate: aRate
    super initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDistance.
    perMileRate := aRate.
    ^ self.

StandardRide >> rideType
    ^ 'Standard'.

StandardRide >> fare
    | baseFee |
    baseFee := 2.50.
    ^ baseFee + (self distance * perMileRate).


Ride subclass: #PremiumRide
    instanceVariableNames: 'perMileRate premiumMultiplier'
    classVariableNames: ''
    package: 'RideSharingSystem'.

PremiumRide >> initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDistance perMileRate: aRate multiplier: aMultiplier
    super initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDistance.
    perMileRate := aRate.
    premiumMultiplier := aMultiplier.
    ^ self.

PremiumRide >> rideType
    ^ 'Premium'.

PremiumRide >> fare
    | baseFee |
    baseFee := 5.00.
    ^ (baseFee + (self distance * perMileRate)) * premiumMultiplier.


Object subclass: #Driver
    instanceVariableNames: 'driverID name rating assignedRides'
    classVariableNames: ''
    package: 'RideSharingSystem'.

Driver >> initializeWithID: anID name: aName rating: aRating
    driverID := anID.
    name := aName.
    rating := aRating.
    assignedRides := OrderedCollection new.
    ^ self.

Driver >> addRide: aRide
    assignedRides add: aRide.

Driver >> driverInfoString
    ^ String streamContents: [ :s |
        s
            nextPutAll: 'DriverID: '; nextPutAll: driverID;
            nextPutAll: ' | Name: '; nextPutAll: name;
            nextPutAll: ' | Rating: '; nextPutAll: rating printString;
            nextPutAll: ' | Completed rides: '; nextPutAll: assignedRides size printString ].

Driver >> printRideHistory
    Transcript cr; show: '-- Driver Ride History (' , name , ') --'; cr.
    assignedRides isEmpty
        ifTrue: [ Transcript show: '(none)'; cr ]
        ifFalse: [ assignedRides do: [ :r | Transcript show: '  ' , r rideDetails; cr ] ].


Object subclass: #Rider
    instanceVariableNames: 'riderID name requestedRides'
    classVariableNames: ''
    package: 'RideSharingSystem'.

Rider >> initializeWithID: anID name: aName
    riderID := anID.
    name := aName.
    requestedRides := OrderedCollection new.
    ^ self.

Rider >> requestRide: aRide
    requestedRides add: aRide.

Rider >> viewRides
    Transcript cr; show: '-- Rider Ride History (' , name , ') --'; cr.
    requestedRides isEmpty
        ifTrue: [ Transcript show: '(none)'; cr ]
        ifFalse: [ requestedRides do: [ :r | Transcript show: '  ' , r rideDetails; cr ] ].


Object subclass: #RideSharingDemo
    instanceVariableNames: ''
    classVariableNames: ''
    package: 'RideSharingSystem'.

RideSharingDemo class >> run
    | rides driver rider |
    Transcript cr; show: '=== Ride Sharing System Demo (Smalltalk) ==='; cr.

    rides := OrderedCollection new.
    rides add: (StandardRide new initializeWithID: 'R-1001' pickup: 'Newark, NJ' dropoff: 'Jersey City, NJ' distance: 12.4 perMileRate: 1.75).
    rides add: (PremiumRide new initializeWithID: 'R-1002' pickup: 'Hoboken, NJ' dropoff: 'Manhattan, NY' distance: 6.8 perMileRate: 2.25 multiplier: 1.35).
    rides add: (StandardRide new initializeWithID: 'R-1003' pickup: 'Edison, NJ' dropoff: 'Princeton, NJ' distance: 18.1 perMileRate: 1.75).
    rides add: (PremiumRide new initializeWithID: 'R-1004' pickup: 'Weehawken, NJ' dropoff: 'Times Square, NY' distance: 4.9 perMileRate: 2.25 multiplier: 1.35).

    driver := Driver new initializeWithID: 'D-501' name: 'Asha Patel' rating: 4.9.
    rider := Rider new initializeWithID: 'U-900' name: 'Kiran'.

    Transcript show: driver driverInfoString; cr.

    "Polymorphism: same message sent to different ride objects"
    rides do: [ :r |
        Transcript show: r rideDetails; cr.
        rider requestRide: r.
        driver addRide: r ].

    rider viewRides.
    driver printRideHistory.

    Transcript show: '=== End Demo ==='; cr.
