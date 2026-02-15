#include <iostream>
#include <iomanip>
#include <memory>
#include <string>
#include <vector>
#include <sstream>

class Ride {
private:
    std::string rideID_;
    std::string pickupLocation_;
    std::string dropoffLocation_;
    double distanceMiles_;

public:
    Ride(std::string rideID, std::string pickup, std::string dropoff, double distanceMiles)
        : rideID_(std::move(rideID)),
          pickupLocation_(std::move(pickup)),
          dropoffLocation_(std::move(dropoff)),
          distanceMiles_(distanceMiles) {}

    virtual ~Ride() = default;

    // Encapsulation via getters
    const std::string& rideID() const { return rideID_; }
    const std::string& pickupLocation() const { return pickupLocation_; }
    const std::string& dropoffLocation() const { return dropoffLocation_; }
    double distanceMiles() const { return distanceMiles_; }

    // Polymorphism: overridden in subclasses
    virtual double fare() const = 0;
    virtual std::string rideType() const = 0;

    virtual std::string rideDetails() const {
        std::ostringstream out;
        out << "RideID: " << rideID_ << " | Type: " << rideType()
            << " | From: " << pickupLocation_ << " -> " << dropoffLocation_
            << " | Distance: " << std::fixed << std::setprecision(2) << distanceMiles_ << " mi"
            << " | Fare: $" << std::fixed << std::setprecision(2) << fare();
        return out.str();
    }
};

class StandardRide : public Ride {
private:
    double perMileRate_;

public:
    StandardRide(std::string rideID, std::string pickup, std::string dropoff, double distanceMiles, double perMileRate = 1.75)
        : Ride(std::move(rideID), std::move(pickup), std::move(dropoff), distanceMiles),
          perMileRate_(perMileRate) {}

    double fare() const override {
        const double baseFee = 2.50;
        return baseFee + (distanceMiles() * perMileRate_);
    }

    std::string rideType() const override { return "Standard"; }
};

class PremiumRide : public Ride {
private:
    double perMileRate_;
    double premiumMultiplier_;

public:
    PremiumRide(std::string rideID, std::string pickup, std::string dropoff, double distanceMiles,
                double perMileRate = 2.25, double premiumMultiplier = 1.35)
        : Ride(std::move(rideID), std::move(pickup), std::move(dropoff), distanceMiles),
          perMileRate_(perMileRate),
          premiumMultiplier_(premiumMultiplier) {}

    double fare() const override {
        const double baseFee = 5.00;
        return (baseFee + (distanceMiles() * perMileRate_)) * premiumMultiplier_;
    }

    std::string rideType() const override { return "Premium"; }
};

class Driver {
private:
    std::string driverID_;
    std::string name_;
    double rating_;
    std::vector<const Ride*> assignedRides_; // private = encapsulation

public:
    Driver(std::string driverID, std::string name, double rating)
        : driverID_(std::move(driverID)), name_(std::move(name)), rating_(rating) {}

    void addRide(const Ride& ride) { assignedRides_.push_back(&ride); }

    std::string getDriverInfo() const {
        std::ostringstream out;
        out << "DriverID: " << driverID_ << " | Name: " << name_
            << " | Rating: " << std::fixed << std::setprecision(1) << rating_
            << " | Completed rides: " << assignedRides_.size();
        return out.str();
    }

    void printRideHistory() const {
        std::cout << "\n-- Driver Ride History (" << name_ << ") --\n";
        if (assignedRides_.empty()) {
            std::cout << "(none)\n";
            return;
        }
        for (const Ride* r : assignedRides_) {
            std::cout << "  " << r->rideDetails() << "\n";
        }
    }
};

class Rider {
private:
    std::string riderID_;
    std::string name_;
    std::vector<const Ride*> requestedRides_; // private = encapsulation

public:
    Rider(std::string riderID, std::string name)
        : riderID_(std::move(riderID)), name_(std::move(name)) {}

    void requestRide(const Ride& ride) { requestedRides_.push_back(&ride); }

    void viewRides() const {
        std::cout << "\n-- Rider Ride History (" << name_ << ") --\n";
        if (requestedRides_.empty()) {
            std::cout << "(none)\n";
            return;
        }
        for (const Ride* r : requestedRides_) {
            std::cout << "  " << r->rideDetails() << "\n";
        }
    }
};

int main() {
    // Polymorphism: same collection holds different ride types
    std::vector<std::unique_ptr<Ride>> rides;
    rides.push_back(std::make_unique<StandardRide>("R-1001", "Newark, NJ", "Jersey City, NJ", 12.4));
    rides.push_back(std::make_unique<PremiumRide>("R-1002", "Hoboken, NJ", "Manhattan, NY", 6.8));
    rides.push_back(std::make_unique<StandardRide>("R-1003", "Edison, NJ", "Princeton, NJ", 18.1));
    rides.push_back(std::make_unique<PremiumRide>("R-1004", "Weehawken, NJ", "Times Square, NY", 4.9));

    Driver driver("D-501", "Asha Patel", 4.9);
    Rider rider("U-900", "Kiran");

    std::cout << "=== Ride Sharing System Demo (C++) ===\n";
    std::cout << driver.getDriverInfo() << "\n";

    for (const auto& r : rides) {
        std::cout << r->rideDetails() << "\n";   // polymorphic dispatch
        rider.requestRide(*r);
        driver.addRide(*r);
    }

    rider.viewRides();
    driver.printRideHistory();

    std::cout << "\n=== End Demo ===\n";
    return 0;
}
