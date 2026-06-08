import Foundation

let HOLIDAYS_LAST_UPDATED = "2026-06-06"

// MARK: - Irish base
private let irish2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,2,2), makeDate(2026,3,17),
    makeDate(2026,4,3), makeDate(2026,4,6), makeDate(2026,5,4),
    makeDate(2026,6,1), makeDate(2026,8,3), makeDate(2026,10,26),
    makeDate(2026,12,25), makeDate(2026,12,26),
]
private let irish2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,2,1), makeDate(2027,3,17),
    makeDate(2027,3,26), makeDate(2027,3,29), makeDate(2027,5,3),
    makeDate(2027,6,7), makeDate(2027,8,2), makeDate(2027,10,25),
    makeDate(2027,12,25), makeDate(2027,12,26), makeDate(2027,12,27), makeDate(2027,12,28),
]
private let irishBase = irish2026.union(irish2027)

// MARK: - India
private let india2026: Set<Date> = [
    makeDate(2026,1,26), makeDate(2026,3,4), makeDate(2026,3,20),
    makeDate(2026,5,11), makeDate(2026,5,27), makeDate(2026,8,15),
    makeDate(2026,8,16), makeDate(2026,8,28), makeDate(2026,10,2),
    makeDate(2026,10,20), makeDate(2026,11,8), makeDate(2026,11,23),
]
private let india2027: Set<Date> = [
    makeDate(2027,1,26), makeDate(2027,3,9), makeDate(2027,3,22),
    makeDate(2027,5,1), makeDate(2027,5,16), makeDate(2027,8,5),
    makeDate(2027,8,15), makeDate(2027,8,17), makeDate(2027,10,2),
    makeDate(2027,10,9), makeDate(2027,10,28), makeDate(2027,11,12),
]
let INDIA_HOLIDAYS = irishBase.union(india2026).union(india2027)

// MARK: - Russia
private let russia2026: Set<Date> = [
    makeDate(2026,1,2), makeDate(2026,1,3), makeDate(2026,1,4),
    makeDate(2026,1,5), makeDate(2026,1,6), makeDate(2026,1,7),
    makeDate(2026,1,8), makeDate(2026,2,23), makeDate(2026,3,8),
    makeDate(2026,5,1), makeDate(2026,5,9), makeDate(2026,6,12), makeDate(2026,11,4),
]
private let russia2027: Set<Date> = [
    makeDate(2027,1,2), makeDate(2027,1,3), makeDate(2027,1,4),
    makeDate(2027,1,5), makeDate(2027,1,6), makeDate(2027,1,7),
    makeDate(2027,1,8), makeDate(2027,2,23), makeDate(2027,3,8),
    makeDate(2027,5,1), makeDate(2027,5,9), makeDate(2027,6,12), makeDate(2027,11,4),
]
let RUSSIA_HOLIDAYS = irishBase.union(russia2026).union(russia2027)

// MARK: - UK
private let uk2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,4,3), makeDate(2026,4,6),
    makeDate(2026,5,4), makeDate(2026,5,25), makeDate(2026,8,31),
    makeDate(2026,12,25), makeDate(2026,12,26),
]
private let uk2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,26), makeDate(2027,3,29),
    makeDate(2027,5,3), makeDate(2027,5,31), makeDate(2027,8,30),
    makeDate(2027,12,27), makeDate(2027,12,28),
]
let UK_HOLIDAYS = irishBase.union(uk2026).union(uk2027)

// MARK: - China
private let china2026: Set<Date> = [
    makeDate(2026,1,1),
    makeDate(2026,2,15), makeDate(2026,2,16), makeDate(2026,2,17),
    makeDate(2026,2,18), makeDate(2026,2,19), makeDate(2026,2,20), makeDate(2026,2,21),
    makeDate(2026,4,4), makeDate(2026,4,5), makeDate(2026,4,6),
    makeDate(2026,5,1), makeDate(2026,5,2), makeDate(2026,5,3), makeDate(2026,5,4), makeDate(2026,5,5),
    makeDate(2026,6,19), makeDate(2026,6,20), makeDate(2026,6,21),
    makeDate(2026,10,1), makeDate(2026,10,2), makeDate(2026,10,3),
    makeDate(2026,10,4), makeDate(2026,10,5), makeDate(2026,10,6), makeDate(2026,10,7),
]
private let china2027: Set<Date> = [
    makeDate(2027,1,1),
    makeDate(2027,2,4), makeDate(2027,2,5), makeDate(2027,2,6),
    makeDate(2027,2,7), makeDate(2027,2,8), makeDate(2027,2,9), makeDate(2027,2,10),
    makeDate(2027,4,4), makeDate(2027,4,5), makeDate(2027,4,6),
    makeDate(2027,5,1), makeDate(2027,5,2), makeDate(2027,5,3),
    makeDate(2027,6,8), makeDate(2027,6,9), makeDate(2027,6,10),
    makeDate(2027,10,1), makeDate(2027,10,2), makeDate(2027,10,3),
    makeDate(2027,10,4), makeDate(2027,10,5), makeDate(2027,10,6), makeDate(2027,10,7),
]
let CHINA_HOLIDAYS = irishBase.union(china2026).union(china2027)

// MARK: - Turkey
private let turkey2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,3,20), makeDate(2026,3,21), makeDate(2026,3,22),
    makeDate(2026,4,23), makeDate(2026,5,1), makeDate(2026,5,19),
    makeDate(2026,5,27), makeDate(2026,5,28), makeDate(2026,5,29), makeDate(2026,5,30),
    makeDate(2026,7,15), makeDate(2026,8,30), makeDate(2026,10,29),
]
private let turkey2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,9), makeDate(2027,3,10), makeDate(2027,3,11),
    makeDate(2027,4,23), makeDate(2027,5,1),
    makeDate(2027,5,16), makeDate(2027,5,17), makeDate(2027,5,18), makeDate(2027,5,19),
    makeDate(2027,7,15), makeDate(2027,8,30), makeDate(2027,10,29),
]
let TURKEY_HOLIDAYS = irishBase.union(turkey2026).union(turkey2027)

// MARK: - UAE
private let uae2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,3,20), makeDate(2026,3,21), makeDate(2026,3,22),
    makeDate(2026,5,26), makeDate(2026,5,27), makeDate(2026,5,28), makeDate(2026,5,29),
    makeDate(2026,6,16), makeDate(2026,8,25), makeDate(2026,12,2), makeDate(2026,12,3),
]
private let uae2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,9), makeDate(2027,3,10), makeDate(2027,3,11),
    makeDate(2027,5,15), makeDate(2027,5,16), makeDate(2027,5,17), makeDate(2027,5,18),
    makeDate(2027,6,5), makeDate(2027,8,14), makeDate(2027,12,2), makeDate(2027,12,3),
]
let UAE_HOLIDAYS = irishBase.union(uae2026).union(uae2027)

// MARK: - Pakistan
private let pakistan2026: Set<Date> = [
    makeDate(2026,2,5), makeDate(2026,3,20), makeDate(2026,3,21), makeDate(2026,3,22),
    makeDate(2026,3,23), makeDate(2026,5,1), makeDate(2026,5,27), makeDate(2026,5,28),
    makeDate(2026,5,29), makeDate(2026,8,14), makeDate(2026,9,6),
    makeDate(2026,11,9), makeDate(2026,12,25),
]
private let pakistan2027: Set<Date> = [
    makeDate(2027,2,5), makeDate(2027,3,9), makeDate(2027,3,10), makeDate(2027,3,11),
    makeDate(2027,3,23), makeDate(2027,5,1), makeDate(2027,5,16), makeDate(2027,5,17),
    makeDate(2027,5,18), makeDate(2027,8,14), makeDate(2027,9,6),
    makeDate(2027,11,9), makeDate(2027,12,25),
]
let PAKISTAN_HOLIDAYS = irishBase.union(pakistan2026).union(pakistan2027)

// MARK: - Germany
private let germany2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,4,3), makeDate(2026,4,6), makeDate(2026,5,1),
    makeDate(2026,5,14), makeDate(2026,5,25), makeDate(2026,10,3),
    makeDate(2026,12,25), makeDate(2026,12,26),
]
private let germany2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,26), makeDate(2027,3,29), makeDate(2027,5,1),
    makeDate(2027,5,6), makeDate(2027,5,17), makeDate(2027,10,3),
    makeDate(2027,12,25), makeDate(2027,12,26),
]
let GERMANY_HOLIDAYS = irishBase.union(germany2026).union(germany2027)

// MARK: - France
private let france2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,4,6), makeDate(2026,5,1), makeDate(2026,5,8),
    makeDate(2026,5,14), makeDate(2026,5,25), makeDate(2026,7,14),
    makeDate(2026,8,15), makeDate(2026,11,1), makeDate(2026,11,11), makeDate(2026,12,25),
]
private let france2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,29), makeDate(2027,5,1), makeDate(2027,5,6),
    makeDate(2027,5,8), makeDate(2027,5,17), makeDate(2027,7,14),
    makeDate(2027,8,15), makeDate(2027,11,1), makeDate(2027,11,11), makeDate(2027,12,25),
]
let FRANCE_HOLIDAYS = irishBase.union(france2026).union(france2027)

// MARK: - Nigeria
private let nigeria2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,3,20), makeDate(2026,3,21),
    makeDate(2026,4,3), makeDate(2026,4,6), makeDate(2026,5,1),
    makeDate(2026,5,27), makeDate(2026,5,28), makeDate(2026,6,12),
    makeDate(2026,10,1), makeDate(2026,12,25), makeDate(2026,12,26),
]
private let nigeria2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,9), makeDate(2027,3,10),
    makeDate(2027,3,26), makeDate(2027,3,29), makeDate(2027,5,1),
    makeDate(2027,5,16), makeDate(2027,5,17), makeDate(2027,6,12),
    makeDate(2027,10,1), makeDate(2027,12,25), makeDate(2027,12,26),
]
let NIGERIA_HOLIDAYS = irishBase.union(nigeria2026).union(nigeria2027)

// MARK: - South Africa
private let southAfrica2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,3,21), makeDate(2026,4,3), makeDate(2026,4,6),
    makeDate(2026,4,27), makeDate(2026,5,1), makeDate(2026,6,16),
    makeDate(2026,8,9), makeDate(2026,8,10), makeDate(2026,9,24),
    makeDate(2026,12,16), makeDate(2026,12,25), makeDate(2026,12,26),
]
private let southAfrica2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,21), makeDate(2027,3,22),
    makeDate(2027,3,26), makeDate(2027,3,29), makeDate(2027,4,27),
    makeDate(2027,5,1), makeDate(2027,5,3), makeDate(2027,6,16),
    makeDate(2027,8,9), makeDate(2027,9,24), makeDate(2027,12,16),
    makeDate(2027,12,25), makeDate(2027,12,26),
]
let SOUTH_AFRICA_HOLIDAYS = irishBase.union(southAfrica2026).union(southAfrica2027)

// MARK: - Philippines
private let philippines2026: Set<Date> = [
    makeDate(2026,1,1), makeDate(2026,4,2), makeDate(2026,4,3), makeDate(2026,4,9),
    makeDate(2026,5,1), makeDate(2026,6,12), makeDate(2026,8,31),
    makeDate(2026,11,1), makeDate(2026,11,30), makeDate(2026,12,25), makeDate(2026,12,30),
]
private let philippines2027: Set<Date> = [
    makeDate(2027,1,1), makeDate(2027,3,25), makeDate(2027,3,26), makeDate(2027,4,9),
    makeDate(2027,5,1), makeDate(2027,5,3), makeDate(2027,6,12), makeDate(2027,8,30),
    makeDate(2027,11,1), makeDate(2027,11,30), makeDate(2027,12,25), makeDate(2027,12,30),
]
let PHILIPPINES_HOLIDAYS = irishBase.union(philippines2026).union(philippines2027)

// MARK: - Bangladesh
private let bangladesh2026: Set<Date> = [
    makeDate(2026,2,21), makeDate(2026,3,17), makeDate(2026,3,20),
    makeDate(2026,3,21), makeDate(2026,3,22), makeDate(2026,3,26),
    makeDate(2026,4,14), makeDate(2026,5,1), makeDate(2026,5,27),
    makeDate(2026,5,28), makeDate(2026,5,29), makeDate(2026,8,15),
    makeDate(2026,12,16), makeDate(2026,12,25),
]
private let bangladesh2027: Set<Date> = [
    makeDate(2027,2,21), makeDate(2027,3,9), makeDate(2027,3,10),
    makeDate(2027,3,11), makeDate(2027,3,17), makeDate(2027,3,26),
    makeDate(2027,4,14), makeDate(2027,5,1), makeDate(2027,5,16),
    makeDate(2027,5,17), makeDate(2027,5,18), makeDate(2027,8,15),
    makeDate(2027,12,16), makeDate(2027,12,25),
]
let BANGLADESH_HOLIDAYS = irishBase.union(bangladesh2026).union(bangladesh2027)

let ALL_HOLIDAYS = INDIA_HOLIDAYS
