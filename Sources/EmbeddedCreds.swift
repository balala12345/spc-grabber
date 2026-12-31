import Foundation

// 内嵌凭据：
//  - dev1024: Apple FPS SDK Development Credentials（CN=Partner2，RSA-1024，Apple 签发，公开 dev 凭据）
//  - self2048: 自签 RSA-2048，克隆了 dev 证书的 Apple FPS OID 扩展（1.2.840.113635.100.6.13.1.3/.4）
enum EmbeddedCreds {
    static let dev1024Cert: Data = Data(base64Encoded: [
        "MIIDfTCCAmWgAwIBAgIIboBT3GOPJ50wDQYJKoZIhvcNAQEFBQAwfTELMAkGA1UEBhMCVVMxEzAR",
        "BgNVBAoMCkFwcGxlIEluYy4xJjAkBgNVBAsMHUFwcGxlIENlcnRpZmljYXRpb24gQXV0aG9yaXR5",
        "MTEwLwYDVQQDDChEUk0gVGVjaG5vbG9naWVzIENlcnRpZmljYXRpb24gQXV0aG9yaXR5MB4XDTEx",
        "MTAxODAxNTcyMloXDTEzMTAxNzAxNTcyMlowRjERMA8GA1UEAwwIUGFydG5lcjIxETAPBgNVBAsM",
        "CFBhcnRuZXIyMREwDwYDVQQKDAhQYXJ0bmVyMjELMAkGA1UEBhMCVVMwgZ8wDQYJKoZIhvcNAQEB",
        "BQADgY0AMIGJAoGBALReAQ24va6MquxUkOyrVLE0vjc3rv3a16qndKKKGL6afpkN19xc/cWw9A2W",
        "0FCSJYgkY+iyhGPAO4BLWe0QSonJz08GdeEMS2wmj87h8PLe6Yyu8Ida3hH+snc7hv2bxX5AI72E",
        "TSQWlElky3tHLCYV2tqbTW4BGQZvvE4LfM+tAgMBAAGjgbswgbgwJwYLKoZIhvdjZAYNAQMEGAGA",
        "gEeXuoURG4c6qSNQztlZmgq9dM3kTzAvBgsqhkiG92NkBg0BBAQgAaWxaRPd6O3itrSL3iqhd3fc",
        "pUMMhDQTIebXMN1IfmQwHQYDVR0OBBYEFDdUHOfoNQC1nqz9IzDvC/WJR1ssMAwGA1UdEwEB/wQC",
        "MAAwHwYDVR0jBBgwFoAU6rShbWWjpF5JZST6HCRnrVoa0DMwDgYDVR0PAQH/BAQDAgUgMA0GCSqG",
        "SIb3DQEBBQUAA4IBAQB4gFunl0sKeqGza5fdDd9Dj0O+rutFPqIFFLY60QgljQdkzaHegMBqoON3",
        "I2KWRxgOeaewArmlgZjK8LoTv++HALB1Thf7N9AulyWVCg7Ji/hFKhTNpbNWBXSkKYn1QpcnohAn",
        "jLsrNED7R0b4A7z1yBhUjU96uRsKU+Dd6St9XMlvvK49iSWNadfz7IictPrOjvHj4hRzepE43U5u",
        "nevsth2FXu553LMCZw7gy4h9IMYU4NZSWhf5z+wYpjtzYxdoqynjvihqFdGqYDC2drzpLLhaCXZh",
        "ZUq2D1mXoQaY6URsYkp6FRwIAx++KnIwE7Q3kK6s+5sRpKK4zZ0y0O9Z",
    ].joined())!

    static let dev1024Key: Data = Data(base64Encoded: [
        "MIICdgIBADANBgkqhkiG9w0BAQEFAASCAmAwggJcAgEAAoGBALReAQ24va6MquxUkOyrVLE0vjc3",
        "rv3a16qndKKKGL6afpkN19xc/cWw9A2W0FCSJYgkY+iyhGPAO4BLWe0QSonJz08GdeEMS2wmj87h",
        "8PLe6Yyu8Ida3hH+snc7hv2bxX5AI72ETSQWlElky3tHLCYV2tqbTW4BGQZvvE4LfM+tAgMBAAEC",
        "gYEAg76+SkWM13iMSL+kdBrZa+64miCkQ2ycZ1yVhzwTwvWaTzWbXKzX+JS+T0a/tnppy7249Hmg",
        "1jPNwnJHpy9lIXG0YhmdY10M4AHvVv5ioy+PeWvoyBR0xSBR/FkQNcsSEihXPJBYi35/qGNIb+HP",
        "LD4mCWjiiAJY+xXdLpQbZYECQQDkc910YhRrfiTb8QZCrIICjhViUJR0IVOn354UhR516q6CxIhm",
        "GBuVP4VK8w9gBG4b/LAug6K9HLV0WXR0gHWxAkEAyh3IyyQrSvfXaSuj5RGrxXGXDBjR+/asXVpL",
        "T9yVBTDk4f87EScODPeXc81NcMJxAOH3DIRlXRKAintJgIOsvQJASjwcSiVU3VkwQQghMKk91fa1",
        "nCzzEImD1ZkklSZsr4SDEJssd4B99hGeDqzM4jaOUSnbVkIQL8OUcypeXT0hAQJAZKcSgL+hY7Mr",
        "Li/Sbdgv/6LCwv51TBIa4l5+FOZXu/8ObNGLG86kO6btYHkEMLxURElDm5MvW3tEUjJ1dy+bzQJA",
        "f8TXuZZPro896qWgB9If/m0nJqTaBqCS4WcyHvv0lEWuXlggiICH6rkORyNbDp6eLk7j5S7BdGnb",
        "29lrGYOUgQ==",
    ].joined())!

    static let self2048Cert: Data = Data(base64Encoded: [
        "MIID1jCCAr6gAwIBAgIUeiL3Wx0l0RdmSKUtffs3PyjJNYQwDQYJKoZIhvcNAQELBQAwRjELMAkG",
        "A1UEBhMCVVMxETAPBgNVBAoMCFBhcnRuZXIyMREwDwYDVQQLDAhQYXJ0bmVyMjERMA8GA1UEAwwI",
        "UGFydG5lcjIwHhcNMTExMDE4MDAwMDAwWhcNNDAxMDE3MDAwMDAwWjBGMQswCQYDVQQGEwJVUzER",
        "MA8GA1UECgwIUGFydG5lcjIxETAPBgNVBAsMCFBhcnRuZXIyMREwDwYDVQQDDAhQYXJ0bmVyMjCC",
        "ASIwDQYJKoZIhvcNAQEBBQADggEPADCCAQoCggEBAPeVVbK1UkIu3F69E2M2bM7ROj2grgKUKvmQ",
        "OGT/X6QuKbi4u4qeRqXsEfDcLQLeNdyUBofVv8TmwvLODMy5lT6mCkoCULM8hIcU9z7g1yvKf/3X",
        "HXtZu0ccpXjxad+t6j2qjTQiN9o8W2IwkR6sb6R3VOCO/GHmnUto/kuixqT9Ni+mfqaLinuYvUN1",
        "fYk+m0X1pMNM2mc9iWG+t7EAd2eZESwCsSKuj/YZpsKN9Qes1ujCqUkm7z2fiiL9rQzbcjj5R2yJ",
        "u4usqb9gZC5stUtXWFbQ8TqJtG5TESxkNwxUOVYCFW3xkn88Dpp3FV5vy2+8zVo6We4zk/BbcsS1",
        "MXECAwEAAaOBuzCBuDAMBgNVHRMBAf8EAjAAMA4GA1UdDwEB/wQEAwIFIDAdBgNVHQ4EFgQUzCua",
        "p9VB2I12fzB43aOWsBjIyZAwHwYDVR0jBBgwFoAU6rShbWWjpF5JZST6HCRnrVoa0DMwJwYLKoZI",
        "hvdjZAYNAQMEGAGAgEeXuoURG4c6qSNQztlZmgq9dM3kTzAvBgsqhkiG92NkBg0BBAQgAaWxaRPd",
        "6O3itrSL3iqhd3fcpUMMhDQTIebXMN1IfmQwDQYJKoZIhvcNAQELBQADggEBAI9fpF/vnWIpSV3F",
        "qUa5QT9rbkeDArFrK1jXDskjrd9D96gjglsaU8YwdmHghCSClSHEdK20sjKyH/5mpoT50lc4xzrG",
        "6HpaJvMZaU39+2jyLeqs5KrSYUMLcR9y/b1bJEThHcHWSrBFsdLqoYIoVNGOjXiJXQkL6YvS+Dba",
        "lrkkCmoEF0AOY0JeJF+eycAhElHA52q6hrgcO+AJWmQAToZt4rganLztYggr0lB2yALE+ut0So/Q",
        "u0FGRe+CV4mH92v+blr99FvhcfNgoKPQa3aWjiMEysW/ZChvPxc+DVAX/njxVl+A5+KgaAa+4zGZ",
        "pBzLFhJJ40ohnXofU/0OVZ4=",
    ].joined())!

    static let self2048Key: Data = Data(base64Encoded: [
        "MIIEpAIBAAKCAQEA95VVsrVSQi7cXr0TYzZsztE6PaCuApQq+ZA4ZP9fpC4puLi7ip5GpewR8Nwt",
        "At413JQGh9W/xObC8s4MzLmVPqYKSgJQszyEhxT3PuDXK8p//dcde1m7RxylePFp363qPaqNNCI3",
        "2jxbYjCRHqxvpHdU4I78YeadS2j+S6LGpP02L6Z+pouKe5i9Q3V9iT6bRfWkw0zaZz2JYb63sQB3",
        "Z5kRLAKxIq6P9hmmwo31B6zW6MKpSSbvPZ+KIv2tDNtyOPlHbIm7i6ypv2BkLmy1S1dYVtDxOom0",
        "blMRLGQ3DFQ5VgIVbfGSfzwOmncVXm/Lb7zNWjpZ7jOT8FtyxLUxcQIDAQABAoIBAF8Z9987kytl",
        "ALVLf6T+hPE0oWCG1hCbhZ5zbZYuGjjgmpogK7nlblHRylpw2MFfReVC3vdSfeVOltfZmkURjGiS",
        "MyWWmhUfS/DvdsGqcDyb/motNV/qaeu47z7zzK1lCrNBThgWhMnJoXioGzZjGkdcpzfS9NNOWGFd",
        "JUE8d31sHPYXm5IVAqOS3NmBGab0XxtgUgl5Sex9NZ/RR59jlIFGjLJ50+kouqBg8KAjPHNASOth",
        "JEdF4P33Jjfu4b1mU/Uqq4dXwAfNUCCGv0YIY+gtMUFzB6D85YsgCTbOJljX24srYY0gJAw+UkDf",
        "S1YGNDjSjWJljf9D6QQ0LXlu7/kCgYEA/nS+IeF+BdlKjLRBTjDJjK7CV6liwKU18ESvbuNnydkt",
        "wnQF3av0iCdH9yKa2rB2zwoscY0VS2fxpllXF5n9bQ/G28tIZI5cNzmWD2OhpxIJu4Nmpbp7kGOE",
        "kkNaIX8ctCB6gRKDG9WswvUXUKBNS6iDgAu+snRLqgewXgEv7FsCgYEA+RXqmmDHQwQoo/8lq//S",
        "c1Raj3KD/MckuLq20V50dM2pN86jqIoktTPDYL3Jm0LYRM6POYphZ5gC++Xo85J49wflg4HRv8cZ",
        "P+GrqbJ9/mpEWBNLnRPZcEAJX0FQkMWsoAuffX3Y5yuzop8S4xg36bsnv2+vp9V9qa3L84jhcyMC",
        "gYEA+KrB/H5PGAwnzKWDhJQtA2ztw5lnRnit46ZcA3P8w8eX7oZQDTe0ezJYI+4Pg1QcZ2y7ziRg",
        "ARcNktGQSSJWBbT7U2Sv1IVDHT0LpvJo0crQ9A0PzToW8x4uOnnTpRSByo5K6cRbmGISuVunc0WV",
        "BDEkgYf4zpDUOM/Wzac/XC0CgYBRbA+fXUllp8NdMHdxDRQPLSDZSVbJ15Mya559PEIXOG87Ven7",
        "mwS60uvoAMIZZbVqcJcy+QA0K+W10AbhMB0oq0UkQth8tymSz0MdGsLC2pvyqoQKGcX3QoeNwr0C",
        "RgvS2VnOXMf9cTSsURGMeIs2dT5d/rVNyKTmRXCo8DK6PwKBgQCmtaG6m36nwobsx1UY4U3Xfk3P",
        "26n10jKxFBOoDPMnV9KFIwgVUyr+nuVhtKcYzMYkgNzRxKAjmf6s2oadIis3ArIIHpkGjeMhoa7x",
        "ExEC42rx1m7JzBZvFCQsPh9HVK0wv5nwjgYOLsk3OWyC0t/IQMv4uXPlh9JcXTY2vJID1w==",
    ].joined())!
}
