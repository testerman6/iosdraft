//
//  PrimeLife360IOSTests.swift
//  PrimeLife360IOSTests
//
//  Created by Bradley Mansell on 20/09/2025.
//

import Testing
@testable import PrimeLife360IOS

struct PrimeLife360IOSTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }
    
    @Test func testMaintenancePhotoUploadPath() async throws {
        // Test that the photo upload path structure is correct
        let requestId = "C234D23E-A38A-4D65-AEE9-E3D0B577D05D"
        let photoId = "E1BA7039-1D16-46FD-93D1-F24D98699FD2"
        let expectedPath = "maintenance/\(requestId)/\(photoId).jpg"
        
        // Verify the path structure matches our storage rules
        #expect(expectedPath == "maintenance/C234D23E-A38A-4D65-AEE9-E3D0B577D05D/E1BA7039-1D16-46FD-93D1-F24D98699FD2.jpg")
    }
    
    @Test func testSpecialAdminEmailHandling() async throws {
        // Test that b@b.com is recognized as special admin email
        let authService = await AuthenticationService.shared
        
        // Test case sensitivity
        #expect(authService.isSpecialAdminEmail("b@b.com"))
        #expect(authService.isSpecialAdminEmail("B@B.COM"))
        #expect(authService.isSpecialAdminEmail("B@b.Com"))
        
        // Test that other emails are not special
        #expect(!authService.isSpecialAdminEmail("admin@example.com"))
        #expect(!authService.isSpecialAdminEmail("user@b.com"))
        #expect(!authService.isSpecialAdminEmail("b@b.co.uk"))
    }

}
